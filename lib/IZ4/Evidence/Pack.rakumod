# Copyright Nige Ltd. Author: Nigel Hamilton.
# Checking an evidence pack (iz4-exchange/1): a folder holding
# manifest.json, bundles/<bundle_sha256>.json and objects/<sha256>.  The
# pack is untrusted until checked: it is measured before it is read, a
# link or a file the manifest does not list is refused, and every digest
# is worked out again from the bytes.  A signature iz4 could not check is
# 'unavailable', never valid: the pack says who claims what, and only a
# checked signature says they really said it.
unit module IZ4::Evidence::Pack;

use IZ4;
use IZ4::Settings;
use IZ4::Evidence::JSON;
use IZ4::Evidence::Base64;
use IZ4::Evidence::Statement;
use IZ4::Evidence::Predicates;

constant EXCHANGE-SCHEMA is export = 'iz4-exchange/1';
constant DSSE-PAYLOAD-TYPE is export = 'application/vnd.in-toto+json';

#| Predicates another project owns and iz4 reads but does not evaluate.
constant FOREIGN-PREDICATES is export = <https://srcpans.com/attestations/recipe-release/v1>;

#| What became of one bundle.  'rejected' has a problem; 'unavailable'
#| is well formed but its signature was not checked; 'valid' is well
#| formed and signed by a key the person trusts.
class Finding is export {
    has Str $.bundle-sha256;
    has Str $.statement-sha256;
    has Str $.predicate    is rw = '';
    has Str $.subject      is rw = '';
    has Str $.status       is rw = 'unavailable';
    has Str @.reasons;
    has Str $.detail       is rw = '';
    has     $.statement    is rw;          # the statement as read, once it is well formed
    has Str $.signer       is rw = '';     # the trusted key that made the signature

    method reject(Str $code, Str $detail) { $!status = 'rejected'; @!reasons.push($code); $!detail ||= $detail; self }
    method note(Str $code)                { @!reasons.push($code) unless $code ∈ @!reasons; self }

    method Hash(--> Hash) {
        %( bundle_sha256 => $!bundle-sha256, statement_sha256 => $!statement-sha256, predicate_type => $!predicate,
           subject_sha256 => $!subject, status => $!status, reasons => @!reasons.Array, detail => $!detail,
           |(signed_by => $!signer if $!signer) );
    }
}

class X::IZ4::Pack is Exception is export {
    has Str $.code;
    has Str $.why;
    method message(--> Str) { "{$!code}: {$!why}" }
}

sub refuse(Str $code, Str $why) { X::IZ4::Pack.new(:$code, :$why).throw }

#| Check a whole pack.  &signature-check is given the Finding, the bundle
#| and the pack and answers 'valid', 'unavailable' or a rejection reason
#| code; without one every signature is 'unavailable'.  &judge-signers,
#| given every Finding once all are read, takes back a good signature
#| from a key that may not say what it signed.
sub check-pack(IO::Path $dir, :&signature-check, :&judge-signers --> Hash) is export {
    my %read = read-pack($dir, :&signature-check, :&judge-signers);
    return %read<refusal> if %read<refusal>;
    pack-verdict(%read<findings>, %read<missing>);
}

#| Every bundle of a pack as a Finding, with the objects it lacks, or the
#| refusal of the whole pack when its layout or manifest is wrong.
sub read-pack(IO::Path $dir, :&signature-check, :&judge-signers --> Hash) is export {
    my %manifest = try-manifest($dir);
    return %( refusal => %manifest ) if %manifest<status> eq 'rejected';
    my @findings = %manifest<manifest><bundles>.map({ check-bundle($dir, $_, :&signature-check) });
    judge-signers(@findings) with &judge-signers;
    my @missing  = %manifest<manifest><objects>.grep({ !object-is-whole($dir, $_) });
    %( findings => @findings, missing => @missing );
}

sub try-manifest(IO::Path $dir --> Hash) {
    CATCH { when X::IZ4::Pack { return %( status => 'rejected', reasons => [.code], detail => .why, bundles => [], missing_objects => [] ) } }
    measure-pack($dir);
    %( status => 'read', manifest => read-manifest($dir) );
}

#| The pack as a whole: rejected if anything in it is, unverified while
#| any signature is unchecked, verified only when every one was.
sub pack-verdict(@findings, @missing --> Hash) {
    my @reasons = @missing ?? ['MISSING_OBJECT'] !! [];
    %( status => status-of(@findings».status, @missing), :@reasons, bundles => @findings».Hash.Array, missing_objects => @missing.Array );
}

sub status-of(@statuses, @missing --> Str) {
    return 'rejected'   if @missing || 'rejected' ∈ @statuses;
    return 'empty'      unless @statuses;
    return 'unverified' if 'unavailable' ∈ @statuses;
    'verified';
}

# -------------------------------------------------------------- the folder

#| Walk the pack before reading it: no links, nothing but the three
#| places, and no more bytes than PACK-MOST-BYTES.
sub measure-pack(IO::Path $dir) {
    refuse('NOT_A_PACK', "{$dir} is not a folder") unless $dir.d;
    refuse('LINK', "{$dir} is a link") if $dir.l;
    my $bytes = 0;
    for $dir.dir -> $entry {
        refuse('LINK', "{$entry.basename} is a link") if $entry.l;
        $bytes += measure-entry($entry);
        refuse('TOO_LARGE', "the pack is larger than {PACK-MOST-BYTES} bytes") if $bytes > PACK-MOST-BYTES;
    }
}

sub measure-entry(IO::Path $entry --> Int) {
    given $entry.basename {
        when 'manifest.json'           { return $entry.s if $entry.f }
        when 'bundles' | 'objects'     { return measure-folder($entry) if $entry.d }
    }
    refuse('UNEXPECTED_FILE', "{$entry.basename} is not part of an iz4-exchange/1 pack");
}

#| A folder of the pack holds files named by their digest, and nothing else.
sub measure-folder(IO::Path $folder --> Int) {
    my $bytes = 0;
    my @entries = $folder.dir;
    refuse('TOO_LARGE', "{$folder.basename} holds more than {PACK-MOST-ENTRIES} files") if @entries > PACK-MOST-ENTRIES;
    for @entries -> $f {
        refuse('LINK', "{$folder.basename}/{$f.basename} is a link") if $f.l;
        refuse('UNEXPECTED_FILE', "{$folder.basename}/{$f.basename} is not a file named by its digest") unless is-digest-named($folder, $f);
        $bytes += $f.s;
    }
    $bytes;
}

sub is-digest-named(IO::Path $folder, IO::Path $f --> Bool) {
    return False unless $f.f;
    my $name = $folder.basename eq 'bundles' ?? $f.basename.subst(/ '.json' $ /, '') !! $f.basename;
    is-sha256($name) && ($folder.basename eq 'objects' || $f.basename.ends-with('.json'));
}

# -------------------------------------------------------------- manifest

#| The manifest: an inventory only, never trust.  Its lists are sorted by
#| digest and hold each digest once, so two packs with the same contents
#| have the same manifest.
sub read-manifest(IO::Path $dir --> Hash) {
    my $file = $dir.add('manifest.json');
    refuse('MISSING_MANIFEST', 'the pack has no manifest.json') unless $file.f;
    my $m = try strict-json($file.slurp(:bin));
    refuse('MALFORMED', 'manifest.json: ' ~ $!.message) without $m;
    manifest-problem($m).&{ refuse('MALFORMED', 'manifest.json: ' ~ $_) if $_ };
    $m;
}

sub manifest-problem($m --> Str) {
    return 'not an object' unless $m ~~ Associative;
    return 'it needs exactly schema, bundles and objects' unless $m.keys.sort.List eqv <bundles objects schema>.List;
    return "schema must be {EXCHANGE-SCHEMA}" unless $m<schema> eqv EXCHANGE-SCHEMA;
    return "bundles and objects must be lists" unless $m<bundles> ~~ Positional && $m<objects> ~~ Positional;
    return "more than {PACK-MOST-ENTRIES} entries" if $m<bundles> + $m<objects> > PACK-MOST-ENTRIES;
    return 'each bundle entry needs exactly bundle_sha256 and statement_sha256, as digests'
        unless $m<bundles>.all ~~ { $_ ~~ Associative && .keys.sort.List eqv <bundle_sha256 statement_sha256>.List && is-sha256(.<bundle_sha256>) && is-sha256(.<statement_sha256>) };
    return 'each object must be a digest' unless $m<objects>.all ~~ { is-sha256($_) };
    return 'bundles must be sorted by bundle_sha256, each once' unless is-strictly-sorted($m<bundles>.map(*<bundle_sha256>));
    return 'objects must be sorted, each once' unless is-strictly-sorted($m<objects>.list);
    '';
}

sub is-strictly-sorted(@digests --> Bool) { so @digests.rotor(2 => -1).map({ .[0] lt .[1] }).all }

sub object-is-whole(IO::Path $dir, Str $digest --> Bool) {
    my $f = $dir.add('objects').add($digest);
    $f.f && sha256-file($f) eq $digest;
}

# -------------------------------------------------------------- one bundle

#| One bundle, checked from its bytes up: the file's digest, the DSSE
#| envelope, the statement's digest, then the statement itself.
sub check-bundle(IO::Path $dir, %entry, :&signature-check --> Finding) {
    my $finding = Finding.new(bundle-sha256 => %entry<bundle_sha256>, statement-sha256 => %entry<statement_sha256>);
    my $file = $dir.add('bundles').add(%entry<bundle_sha256> ~ '.json');
    return $finding.reject('MISSING_BUNDLE', 'the manifest lists a bundle the pack does not hold') unless $file.f;
    return $finding.reject('DIGEST_MISMATCH', 'the bundle is not the bytes its name says') unless sha256-file($file) eq %entry<bundle_sha256>;

    my $bundle = try strict-json($file.slurp(:bin));
    return $finding.reject('MALFORMED', $!.message) without $bundle;
    my $payload = envelope-payload($finding, $bundle) // return $finding;
    return $finding.reject('DIGEST_MISMATCH', 'the statement is not the bytes the manifest says') unless sha256-of($payload) eq %entry<statement_sha256>;
    check-statement($finding, $payload);
    return $finding if $finding.status eq 'rejected';
    settle-signature($finding, $bundle, $dir, &signature-check);
}

#| The payload of the bundle's DSSE envelope, or Nil with the finding
#| rejected.  One signature a bundle: several signers are several bundles.
sub envelope-payload(Finding $finding, $bundle --> Blob) {
    my $envelope = $bundle ~~ Associative ?? $bundle<dsseEnvelope> !! Nil;
    return fail-with($finding, 'MALFORMED', 'the bundle has no dsseEnvelope') unless $envelope ~~ Associative;
    return fail-with($finding, 'MALFORMED', "the payload type must be {DSSE-PAYLOAD-TYPE}") unless $envelope<payloadType> eqv DSSE-PAYLOAD-TYPE;
    return fail-with($finding, 'MALFORMED', 'a bundle carries exactly one signature') unless $envelope<signatures> ~~ Positional && $envelope<signatures> == 1;
    my $payload = $envelope<payload> ~~ Str ?? from-base64($envelope<payload>) !! Nil;
    return fail-with($finding, 'MALFORMED', 'the payload is not strict base64') without $payload;
    $payload;
}

sub fail-with(Finding $finding, Str $code, Str $why) { $finding.reject($code, $why); Nil }

#| The statement: in-toto v1, one subject by sha256, a predicate iz4 knows
#| in exactly the shape its type requires.
sub check-statement(Finding $finding, Blob $payload) {
    my $s = try strict-json($payload);
    return $finding.reject('MALFORMED', 'statement: ' ~ $!.message) without $s;
    return $finding.reject('MALFORMED', 'statement: not in-toto Statement v1') unless $s ~~ Associative && $s<_type> eqv STATEMENT-TYPE;
    return $finding.reject('MALFORMED', 'statement: it needs exactly _type, subject, predicateType and predicate')
        unless $s.keys.sort.List eqv <_type predicate predicateType subject>.List;
    my $why = subject-problem($s<subject>);
    return $finding.reject('MISSING_SUBJECT', "statement: $why") if $why;
    $finding.statement = $s;
    $finding.subject   = $s<subject>[0]<digest><sha256>;
    $finding.predicate = $s<predicateType> // '';
    check-predicate($finding, $s<predicateType>, $s<predicate>);
}

sub subject-problem($subject --> Str) {
    return 'a statement has exactly one subject' unless $subject ~~ Positional && $subject == 1;
    my $one = $subject[0];
    return 'the subject needs exactly name and digest' unless $one ~~ Associative && $one.keys.sort.List eqv <digest name>.List;
    return 'the subject is named by a non-empty string' unless $one<name> ~~ Str && $one<name>.chars;
    return "the subject's digest is sha256 alone, 64 lower-case hex digits"
        unless $one<digest> ~~ Associative && $one<digest>.keys.List eqv ('sha256',) && is-sha256($one<digest><sha256>);
    '';
}

sub check-predicate(Finding $finding, $type, $predicate) {
    return $finding.note('FOREIGN_PREDICATE') if $type ~~ Str && $type ∈ FOREIGN-PREDICATES;
    my $short = $type ~~ Str ?? predicate-short($type) !! Nil;
    return $finding.reject('UNKNOWN_PREDICATE', "statement: '{$type // ''}' is not a predicate iz4 knows") without $short;
    my $why = predicate-problem($short, $predicate);
    $finding.reject('MALFORMED', "statement: $why") if $why;
}

#| Who signed: only a check against a key the person trusts says so.
sub settle-signature(Finding $finding, $bundle, IO::Path $dir, &signature-check --> Finding) {
    return $finding.note('NO_VERIFIER') without &signature-check;
    my $answer = signature-check($finding, $bundle, $dir);
    given $answer {
        when 'valid'       { $finding.status = 'valid' }
        when 'unavailable' { $finding.note('UNKNOWN_KEY') }
        default            { $finding.reject($answer, 'the signature does not check') }
    }
    $finding;
}

#| sha256 of bytes in memory.
sub sha256-of(Blob $bytes --> Str) is export {
    my $tmp = $*TMPDIR.add("iz4-bytes-{$*PID}-{(^1_000_000_000).pick}");
    LEAVE { try $tmp.unlink }
    $tmp.spurt($bytes);
    sha256-file($tmp);
}
