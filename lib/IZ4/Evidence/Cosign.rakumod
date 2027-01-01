# Copyright Nige Ltd. Author: Nigel Hamilton.
# The line to Cosign, Sigstore's own tool.  It signs and it checks; iz4
# has no cryptography of its own.  It is told of no authority and no
# service, so it has nobody to ask, and where bwrap is on the machine it
# runs with no network at all.  Only versions the tests have seen are
# used: a newer Cosign may write other bytes.
unit module IZ4::Evidence::Cosign;

use IZ4::Settings;

#| Cosign with no public authorities, and no transparency log or
#| timestamp service to send anything to.
constant NO-AUTHORITIES = '{"mediaType":"application/vnd.dev.sigstore.trustedroot+json;version=0.1"}';
constant NO-SERVICES    = '{"mediaType":"application/vnd.dev.sigstore.signingconfig.v0.2+json","rekorTlogConfig":{},"tsaConfig":{}}';

class X::IZ4::Cosign is Exception is export {
    has Str $.why;
    method message(--> Str) { $!why }
}

sub cannot(Str $why) { X::IZ4::Cosign.new(:$why).throw }

class CosignTool is export {
    has IO::Path $.program is required;
    has Str $!version;

    #| The Cosign named in IZ4_COSIGN, or the one on the path, or Nil.
    method found(--> CosignTool) {
        my $named = %*ENV<IZ4_COSIGN>;
        my $program = $named ?? ($named.IO.x ?? $named.IO !! Nil) !! on-the-path('cosign');
        $program.defined ?? CosignTool.new(program => $program.absolute.IO) !! Nil;
    }

    method version(--> Str) {
        $!version //= do {
            my %ran = self!run(['version'], %());
            (%ran<out> ~~ / 'GitVersion:' \s* (\S+) /) ?? ~$0 !! 'unknown';
        }
    }

    #| Whether its answers are ones the tests have seen.
    method is-tested(--> Bool) { self.version ∈ COSIGN-TESTED }

    #| Whether it can run with the network shut away here.
    method is-sealed(--> Bool) { on-the-path('bwrap').defined }

    #| Sign these exact bytes with a key file: the Sigstore bundle's text.
    #| The key's password is Cosign's to ask for, or COSIGN_PASSWORD's.
    method sign(Blob $statement, IO::Path :$key! --> Str) {
        self!must-be-tested;
        my %ran = self!run(-> $at { ('attest-blob', '--statement', "$at/statement", '--key', $key.absolute,
                                     '--signing-config', "$at/services", '--bundle', "$at/bundle", '--yes') },
                           %( statement => $statement, services => NO-SERVICES ), gives => 'bundle');
        %ran<gives> // cannot("Cosign did not sign: {last-words(%ran<err>)}");
    }

    #| Whether this public key made this bundle, about this subject, of this
    #| predicate type.
    method agrees(Str $bundle, IO::Path :$key!, Str :$subject!, Str :$type! --> Bool) {
        self!must-be-tested;
        my %ran = self!run(-> $at { ('verify-blob-attestation', '--bundle', "$at/bundle", '--key', "$at/key", '--type', $type,
                                     '--digest', $subject, '--digestAlg', 'sha256', '--trusted-root', "$at/authorities",
                                     '--rekor-threshold=0', '--timestamp-threshold=0') },
                           %( :$bundle, key => $key.slurp, authorities => NO-AUTHORITIES ));
        %ran<code> == 0;
    }

    method !must-be-tested() {
        return if self.is-tested;
        cannot("Cosign {self.version} is not one iz4 has been tested with ({COSIGN-TESTED.join(', ')})");
    }

    #| Run it in a folder of its own, gone afterwards, reaching nobody.
    method !run($words, %files, Str :$gives --> Hash) {
        my $at = $*TMPDIR.add("iz4-cosign-{$*PID}-{(^1_000_000_000).pick}");
        $at.mkdir;
        LEAVE { .unlink for $at.dir.grep(*.f); try $at.rmdir }
        for %files.kv -> $name, $content { $at.add($name).spurt($content) }
        my @words = $words ~~ Callable ?? $words(~$at) !! $words.list;
        my %alone = PATH => '/usr/bin:/bin', HOME => ~$at, TUF_ROOT => "$at/tuf", |(COSIGN_PASSWORD => $_ with %*ENV<COSIGN_PASSWORD>);
        my $p = run |sealed-in($at), ~$!program, |@words, :out, :err, :in(%*ENV<COSIGN_PASSWORD>.defined ?? False !! $*IN), :env(%alone), :cwd(~$at);
        my %ran = out => $p.out.slurp(:close), err => $p.err.slurp(:close), code => $p.exitcode;
        %ran<gives> = $at.add($gives).slurp if $gives && $at.add($gives).f;
        %ran;
    }
}

#| bwrap's words to shut the network away and write only to one folder,
#| or nothing where there is no bwrap.
sub sealed-in(IO::Path $at --> List) {
    my $bwrap = on-the-path('bwrap') // return ();
    (~$bwrap, |<--ro-bind / / --dev /dev --proc /proc --unshare-net --unshare-pid --die-with-parent>, '--bind', ~$at, ~$at);
}

sub on-the-path(Str $name --> IO::Path) {
    for (%*ENV<PATH> // '').split(':').grep(*.chars) -> $dir {
        my $f = $dir.IO.add($name);
        return $f if $f.f && $f.x;
    }
    Nil;
}

#| The last thing Cosign said that reads as an error, without our folders.
sub last-words(Str $said --> Str) {
    ($said.lines.grep(*.contains('rror')).tail // $said.lines.tail // '').subst(/ '/' \S+ /, '…', :g).substr(0, 200);
}
