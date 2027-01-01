# Copyright Nige Ltd. Author: Nigel Hamilton.
# Whom a person trusts, and for what: a trust file (iz4-trust/1) names
# public keys, the predicates each may sign, and for a promise the
# authorities it may speak for.  A valid signature from a key that may
# not say a thing says nothing: it is left unavailable, never counted.
# The trust file is the person's own; nothing in a pack can add to it.
unit module IZ4::Evidence::Trust;

use IZ4::Evidence::JSON;
use IZ4::Evidence::Statement;
use IZ4::Evidence::Pack;
use IZ4::Evidence::Cosign;

constant TRUST-SCHEMA is export = 'iz4-trust/1';

#| One trusted key and what it may sign.
class TrustedKey is export {
    has Str      $.name;
    has IO::Path $.key;
    has Str      @.may;           # predicate short names, or a foreign predicate's full type
    has Str      @.authorities;   # empty: any authority

    method may-sign(Str $type --> Bool) { (predicate-short($type) // $type) ∈ @!may }

    #| For a promise/v1, only an authority the key speaks for.
    method speaks-for($statement --> Bool) {
        return True unless @!authorities;
        my $authority = $statement<predicate><promise><authority> // return True;
        $authority ∈ @!authorities;
    }
}

class X::IZ4::Trust is Exception is export {
    has Str $.why;
    method message(--> Str) { "the trust file: {$!why}" }
}

sub distrust(Str $why) { X::IZ4::Trust.new(:$why).throw }

#| The keys a trust file names, each file beside it checked to be there.
sub trusted-keys(IO::Path $file --> List) is export {
    my $t = try strict-json($file.slurp(:bin));
    distrust($!.message) without $t;
    distrust("its schema must be {TRUST-SCHEMA}") unless $t ~~ Associative && $t<schema> eqv TRUST-SCHEMA;
    distrust('it needs a list of keys') unless $t<keys> ~~ Positional;
    $t<keys>.map({ trusted-key($file.parent, $_) }).List;
}

sub trusted-key(IO::Path $beside, $entry --> TrustedKey) {
    distrust('each key needs name, key and may') unless $entry ~~ Associative && ($entry<name> & $entry<key> & $entry<may>).defined;
    my $key = $beside.add($entry<key>);
    distrust("the key file {$entry<key>} is not there") unless $key.f;
    TrustedKey.new(name => ~$entry<name>, :$key, may => $entry<may>.list».Str, authorities => ($entry<authorities> // ()).list».Str);
}

#| The check a pack is read with: each bundle tried against the keys that
#| may sign its kind of statement, by Cosign, with nothing fetched.
sub signature-check-by(CosignTool $cosign, @keys --> Callable) is export {
    -> Finding $finding, $bundle, IO::Path $dir {
        my $text = $dir.add('bundles').add($finding.bundle-sha256 ~ '.json').slurp;
        my @allowed = @keys.grep({ .may-sign($finding.predicate) && .speaks-for($finding.statement) });
        my $signer = @allowed.first({ $cosign.agrees($text, key => .key, subject => $finding.subject, type => $finding.predicate) });
        $signer.defined ?? 'valid' !! 'unavailable';
    }
}
