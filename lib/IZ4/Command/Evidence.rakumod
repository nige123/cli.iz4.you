# Copyright Nige Ltd. Author: Nigel Hamilton.
# Signed evidence about promises, on this machine: name a promise exactly
# (promise inspect), write the statement an owner would sign for it
# (promise statement), and check an evidence pack (evidence verify).
# Nothing here uses the network or sends anything anywhere: what leaves
# the machine is a separate, deliberate step.
unit module IZ4::Command::Evidence;

use IZ4;
use IZ4::Git;
use IZ4::Settings;
use IZ4::Intent::Document;
use IZ4::Evidence::JSON;
use IZ4::Evidence::PromiseRef;
use IZ4::Evidence::Statement;
use IZ4::Evidence::Pack;
use IZ4::Evidence::Links;
use IZ4::Evidence::Cosign;
use IZ4::Evidence::Trust;
use IZ4::Evidence::Packing;
use IZ4::Intent::Coach;
use IZ4::Register;
use IZ4::CLI::Talk;
use IZ4::CLI::Naming;
use IZ4::Words;

# ------------------------------------------------------------ inspect

#| The exact reference to one of the project's own promises.
sub promise-inspect-command(Str $which, Str :$file, Bool :$json = False --> Int) is export {
    my ($path, $doc, $promise) = the-promise($which, $file);
    my $ref = promise-ref($path, $doc, $promise);
    my %document = schema => 'iz4-promise-ref/1', promise_ref => $ref.Hash, stage => stage-of($promise.change // ""),
                   authority_checked => False, file => $path.Str;
    return print-json(%document) if $json;
    answer('promise inspect', $promise.id,
        ref-rows($ref),
        [phrase('evidence.authority-not-checked', authority => $doc.namespace)],
        [next-line("iz4 promise statement {$promise.id} --revision {$ref.Hash<revision>}")]);
    0;
}

sub ref-rows(Ordered $ref --> List) {
    $ref.pairs.map({ sprintf('  %-16s %s', .key, .value) }).List;
}


#| The file, the document and the promise a person named.  A foundation
#| name is refused: the foundation is the same in every IZ4, not a
#| project's own promise to declare.
sub the-promise(Str $which, Str $file --> List) {
    my $path = resolve-target($file);
    user-error(phrase('evidence.foundation-is-not-yours', which => $which)) if is-foundation-id($which);
    my $doc = check-doc($path);
    ($path, $doc, pick-invariant($doc, $which));
}

sub print-json(%document --> Int) { say json-encode(%document); 0 }

# ------------------------------------------------------------ statement

#| The exact bytes of the promise/v1 statement an owner would sign, to
#| standard output or a file.  The revision the person reviewed is given
#| back and checked again: if the words changed since, nothing is written.
sub promise-statement-command(Str $which, Str :$revision, Str :$out, Str :$file --> Int) is export {
    my ($, $, $bytes) = reviewed-statement($which, $revision, $file);
    return write-statement($bytes, $out.IO) if $out.defined;
    $*OUT.write($bytes);
    0;
}

#| The promise, its reference and its statement's bytes, when the words
#| are still the ones the person reviewed and a commit holds them.
sub reviewed-statement(Str $which, Str $revision, Str $file --> List) {
    user-error(phrase('evidence.statement-needs-revision')) without $revision;
    my ($path, $doc, $promise) = the-promise($which, $file);
    my $ref = promise-ref($path, $doc, $promise);
    user-error(phrase('evidence.revision-moved', id => $promise.id, given => $revision, now => $ref.Hash<revision>))
        unless $ref.Hash<revision> eq $revision;
    user-error(phrase('evidence.uncommitted', file => $path.basename)) unless is-committed($path);
    ($path, $promise, exact-bytes(promise-statement($ref)));
}

#| The file is exactly as its last commit holds it, so the statement
#| declares words a revision of the project really has.
sub is-committed(IO::Path $path --> Bool) {
    my ($rc, $out, $) = git($path, 'status', '--porcelain', '--', $path.basename);
    $rc == 0 && $out.trim eq '';
}

sub write-statement(Blob $bytes, IO::Path $out --> Int) {
    $out.spurt($bytes);
    answer('promise statement', $out.Str,
        [phrase('evidence.statement-written', file => $out.Str, sha256 => sha256-of($bytes))],
        [phrase('evidence.nothing-left')]);
    0;
}

# ------------------------------------------------------------ verify

#| What an evidence pack establishes, checked here with nothing fetched.
#| Exit 0 when every signature checked, 4 while any could not be, 3 when
#| the pack or a bundle in it is refused.
sub evidence-verify-command(Str $dir, Str :$trust, Bool :$json = False --> Int) is export {
    my %result = check-pack($dir.IO, |trust-for($trust));
    %result<schema>  = 'iz4-evidence-verify/1';
    %result<offline> = True;
    my $code = exit-code-of(%result<status>);
    print-json(%result) if $json;
    show-verdict($dir, %result) unless $json;
    $code;
}

#| With a trust file, each signature is checked by Cosign against the keys
#| it names, and then against what each key may say; without one, none
#| is, and every signature is unavailable.
sub trust-for(Str $trust --> Hash) {
    return %() without $trust;
    my @keys = try trusted-keys($trust.IO);
    user-error($!.message) without @keys[0];
    %(
        signature-check => signature-check-by(the-cosign(), @keys),
        judge-signers   => signer-judge-by(@keys),
    );
}

sub the-cosign(--> CosignTool) {
    my $cosign = CosignTool.found // user-error(phrase('evidence.no-cosign'));
    user-error(phrase('evidence.untested-cosign', version => $cosign.version, tested => COSIGN-TESTED.join(', '))) unless $cosign.is-tested;
    $cosign;
}

sub exit-code-of(Str $status --> Int) {
    given $status {
        when 'verified' { 0 }
        when 'rejected' { 3 }
        default         { 4 }
    }
}

sub show-verdict(Str $dir, %result) {
    my @rows = %result<bundles>.map({ sprintf('  %-11s %s  %s', .<status>, .<statement_sha256>.substr(0, 12), short-type(.<predicate_type>)) });
    answer('evidence verify', $dir,
        [verdict-words(%result)],
        @rows,
        [phrase('evidence.never-more')]);
}

sub verdict-words(%result --> Str) {
    given %result<status> {
        when 'verified'   { phrase('evidence.verdict.verified') }
        when 'unverified' { phrase('evidence.verdict.unverified') }
        when 'rejected'   { phrase('evidence.verdict.rejected', reasons => rejection-reasons(%result)) }
        default           { phrase('evidence.verdict.empty') }
    }
}

#| Why a pack was refused: its own reasons, or those of the bundles in it.
sub rejection-reasons(%result --> Str) {
    my @reasons = |%result<reasons>, |%result<bundles>.grep(*<status> eq 'rejected').map(|*<reasons>);
    @reasons.unique.join(', ');
}

sub short-type(Str $type --> Str) { predicate-short($type) // $type }

# ------------------------------------------------------------ links

#| What implements a promise and who relies on it, as a pack says, each
#| with the standing its evidence earns.  The promise is one of this
#| project's own, or named in full as the pack names it.
sub promise-links-command(Str $which, Str :$pack!, Str :$revision, Str :$trust, Str :$file, Bool :$json = False --> Int) is export {
    my %read = read-pack($pack.IO, |trust-for($trust));
    user-error(phrase('evidence.pack-refused', reasons => %read<refusal><reasons>.join(', '))) if %read<refusal>;
    my %ref   = the-ref-for($which, %read<findings>, :$revision, :$file);
    my %links = links-of(%ref, %read<findings>);
    %links<schema> = 'iz4-promise-links/1';
    return print-json(%links) if $json;
    show-links(%links);
    0;
}

#| The PromiseRef a person means: their own promise when this project has
#| it, otherwise the one revision of that name the pack speaks of.
sub the-ref-for(Str $which, @findings, Str :$revision, Str :$file --> Hash) {
    with try own-ref($which, $file) { return $_ if !$revision.defined || .<revision> eq $revision }
    my @refs = refs-named($which, @findings).grep({ !$revision.defined || .<revision> eq $revision });
    user-error(phrase('evidence.pack-does-not-name', which => $which)) unless @refs;
    user-error(phrase('evidence.which-revision', which => $which, count => @refs.elems)) if @refs > 1;
    @refs.head;
}

sub own-ref(Str $which, Str $file --> Hash) {
    my ($path, $doc, $promise) = the-promise($which, $file);
    promise-ref($path, $doc, $promise).Hash;
}

#| Each distinct PromiseRef the pack's claims name for this promise.
sub refs-named(Str $which, @findings --> List) {
    my @named = @findings.grep(*.statement.defined).map({ .statement<predicate> }).grep(Associative)
                         .map({ .<promise> // .<required_promise> }).grep(Associative).grep({ .<invariant_id> eq $which });
    @named.unique(as => { exact-json($_) }).List;
}

sub show-links(%links) {
    answer('promise links', %links<promise><invariant_id>,
        [phrase('evidence.implemented-by'), |link-rows(%links<implemented_by>)],
        [phrase('evidence.relied-on-by'),   |link-rows(%links<relied_on_by>)],
        other-revisions-line(%links<other_revisions>),
        [phrase('evidence.standings-legend')]);
}

sub link-rows(@links --> List) {
    return (phrase('evidence.no-visible-evidence'),) unless @links;
    my $width = @links.map({ (.<software> // .<consumer>).chars }).max;
    @links.map({ sprintf("  %-12s %-{$width}s  %s", .<standing>, .<software> // .<consumer>, .<revision>) }).List;
}

sub other-revisions-line(Int $count --> List) {
    $count ?? (phrase('evidence.other-revisions', :$count),) !! ();
}

# ------------------------------------------------------------ sign

#| Sign the promise/v1 statement for the revision a person reviewed, on
#| this machine, with their key, into a local pack.  The person sees what
#| will be signed and says yes first.  Nothing leaves the machine, and no
#| public record is made: publishing is a separate, deliberate step.
sub promise-sign-command(Str $which, Str :$revision, Str :$key, Str :$out = 'evidence', Str :$file, Bool :$yes = False --> Int) is export {
    user-error(phrase('evidence.sign-needs-key')) without $key;
    user-error(phrase('evidence.no-such-key', key => $key)) unless $key.IO.f;
    my ($path, $promise, $bytes) = reviewed-statement($which, $revision, $file);
    my $cosign = the-cosign();
    show-what-will-be-signed($promise, $revision, $path, $key, $out, $cosign);
    return 2 unless $yes || the-person-agrees();

    my $bundle = try $cosign.sign($bytes, key => $key.IO);
    user-error($!.message) without $bundle;
    my $digest = add-to-pack($out.IO, :$bundle, statement => $bytes, objects => [$path.slurp(:bin)]);
    answer('promise sign', $promise.id,
        [phrase('evidence.signed', id => $promise.id, folder => $out, bundle => $digest.substr(0, 12))],
        [phrase('evidence.nothing-left')],
        [next-line("iz4 evidence verify $out --trust TRUST-FILE")]);
    0;
}

sub show-what-will-be-signed($promise, Str $revision, IO::Path $path, Str $key, Str $out, CosignTool $cosign) {
    answer('promise sign', $promise.id,
        [phrase('evidence.will-sign', id => $promise.id)],
        (sprintf('  %-10s %s', 'revision', $revision), sprintf('  %-10s %s (sha256 %s)', 'file', $path.Str, sha256-file($path).substr(0, 12)),
         sprintf('  %-10s %s', 'key', $key), sprintf('  %-10s %s, on this machine', 'into', $out)),
        [phrase('evidence.what-it-says'), phrase($cosign.is-sealed ?? 'evidence.sealed' !! 'evidence.not-sealed')]);
}

sub the-person-agrees(--> Bool) {
    user-error(phrase('evidence.sign-needs-yes')) unless interactive();
    yes-no(ask(phrase('evidence.sign-it')), default => False);
}
