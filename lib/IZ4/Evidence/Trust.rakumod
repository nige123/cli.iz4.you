# Copyright Nige Ltd. Author: Nigel Hamilton.
# Whom a person trusts, and for what.  A trust file (iz4-trust/1) names
# public keys, and for each the roles it is given and the names each role
# covers: a key may implement for dispatch.example, and nothing else.
# Two questions are kept apart: who signed (Cosign answers, against the
# keys named here), and whether that key may say this (the roles, the
# scopes, and whether the key has expired or been revoked).  A good
# signature from a key that may not say a thing is never counted: it is
# left unavailable, with the reason.  The trust file is the person's own;
# nothing in a pack can add to it.  The roles and their matching rule are
# the ones srcpans.trust/1 uses, so one person's two trust files agree.
unit module IZ4::Evidence::Trust;

use IZ4::Evidence::JSON;
use IZ4::Evidence::Statement;
use IZ4::Evidence::Pack;
use IZ4::Evidence::Cosign;

constant TRUST-SCHEMA is export = 'iz4-trust/1';

#| The role a key needs to sign each kind of statement.  A withdrawal
#| needs the role of the statement it withdraws.
constant ROLE-OF is export = %(
    'promise/v1'                                         => 'declare',
    'implementation/v1'                                  => 'implement',
    'reliance/v1'                                        => 'rely',
    'verification/v1'                                    => 'verify',
    'https://srcpans.com/attestations/recipe-release/v1' => 'release',
);

constant ROLES is export = ROLE-OF.values.Set;

#| One trusted key: what it may sign, for whom, and until when.
class TrustedKey is export {
    has Str      $.name;
    has IO::Path $.key;
    has          %.may;           # role => the names it covers
    has DateTime $.until;         # after this, the key says nothing
    has Bool     $.revoked = False;

    #| A scope covers a name equal to it, or one under it: dispatch.example
    #| covers dispatch.example/batch-orders-python, never dispatch.example.org.
    method covers(Str $role, Str $name --> Bool) {
        so (%!may{$role} // ()).first({ $name eq $_ || $name.starts-with("$_/") });
    }

    method has-expired(--> Bool) { $!until.defined && $!until < DateTime.now }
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
    $t<keys>.map({ trusted-key($file.parent, $_) }).eager.List;   # eager: a mistake is reported here, not later
}

sub trusted-key(IO::Path $beside, $entry --> TrustedKey) {
    distrust('each key needs name, key and may') unless $entry ~~ Associative && ($entry<name> & $entry<key> & $entry<may>).defined;
    my $key = $beside.add($entry<key>);
    distrust("the key file {$entry<key>} is not there") unless $key.f;
    TrustedKey.new(
        name    => ~$entry<name>,
        :$key,
        may     => roles-of($entry<name>, $entry<may>),
        until   => until-of($entry<name>, $entry<until>),
        revoked => so $entry<revoked>,
    );
}

#| may is a mapping of role to the names it covers; an absent role gives nothing.
sub roles-of(Str() $name, $may --> Hash) {
    distrust("$name: may maps each role to a list of names") unless $may ~~ Associative;
    for $may.kv -> $role, $names {
        distrust("$name: '$role' is not a role (they are {ROLES.keys.sort.join(', ')})") unless $role ∈ ROLES;
        distrust("$name: $role needs a list of names") unless $names ~~ Positional && $names.all ~~ Str;
    }
    $may.map({ .key => .value.list».Str.Array }).Hash;
}

sub until-of(Str() $name, $until --> DateTime) {
    return DateTime without $until;
    my $when = try DateTime.new(~$until);
    distrust("$name: until must be a time such as 2027-06-30T00:00:00Z") without $when;
    $when;
}

# ------------------------------------------------------------ who signed

#| The check a pack is read with: which trusted key, if any, made each
#| signature, asked of Cosign with nothing fetched.  Whether that key may
#| say it is judged after, once the whole pack is read.
sub signature-check-by(CosignTool $cosign, @keys --> Callable) is export {
    -> Finding $finding, $bundle, IO::Path $dir {
        my $text   = $dir.add('bundles').add($finding.bundle-sha256 ~ '.json').slurp;
        my $signer = @keys.first({ $cosign.agrees($text, key => .key, subject => $finding.subject, type => $finding.predicate) });
        $finding.signer = $signer.name with $signer;
        $signer.defined ?? 'valid' !! 'unavailable';
    }
}

# ------------------------------------------------------------ may they say it

#| After the pack is read: each good signature stands only if its key is
#| given the role, and the scope, for what the statement says.
sub signer-judge-by(@keys --> Callable) is export {
    -> @findings {
        my %by-statement = @findings.map({ .statement-sha256 => $_ });
        for @findings.grep(*.status eq 'valid') -> $finding {
            my $key = @keys.first(*.name eq $finding.signer) // next;
            my $why = trust-problem($key, $finding, %by-statement) // next;
            $finding.status = 'unavailable';
            $finding.note($why);
        }
    }
}

#| Why this key may not say this, or Nil when it may.
sub trust-problem(TrustedKey $key, Finding $finding, %by-statement --> Str) {
    return 'KEY_REVOKED' if $key.revoked;
    return 'KEY_EXPIRED' if $key.has-expired;
    my ($role, $name) = role-and-name($finding, %by-statement);
    return 'CLAIM_NOT_HERE' without $role;
    return 'ROLE_NOT_GIVEN'  unless $key.may{$role};
    return 'SCOPE_NOT_GIVEN' unless $name.defined && $key.covers($role, $name);
    Nil;
}

#| The name a statement speaks for (the software, the consumer, the
#| promise's authority, or the claim a verification reports on), or Nil
#| when that cannot be told from the pack.
sub spoken-for(Finding $finding, %by-statement --> Str) is export {
    role-and-name($finding, %by-statement)[1] // Str;
}

#| The role a statement needs, and the name it speaks for.  A verification
#| speaks for the claim it reports on, and a withdrawal for the statement
#| it withdraws; neither can be judged when that is not in the pack.
sub role-and-name(Finding $finding, %by-statement --> List) {
    my $predicate = $finding.statement<predicate>;
    given predicate-short($finding.predicate) // $finding.predicate {
        when 'verification/v1' { name-of-claim(%by-statement{$predicate<claim_sha256>}) }
        when 'withdrawal/v1'   { role-and-name-of(%by-statement{$finding.subject}, %by-statement) }
        default                { ROLE-OF{$finding.predicate} // ROLE-OF{$_}, name-in($_, $predicate) }
    }
}

sub name-of-claim($claim --> List) {
    return (Nil, Nil) without $claim;
    ('verify', name-in(predicate-short($claim.predicate), $claim.statement<predicate>));
}

sub role-and-name-of($withdrawn, %by-statement --> List) {
    return (Nil, Nil) without $withdrawn;
    return (Nil, Nil) if predicate-short($withdrawn.predicate) eq 'withdrawal/v1';   # never a chain of withdrawals
    role-and-name($withdrawn, %by-statement);
}

#| The name a statement speaks for, by its kind.
sub name-in(Str $kind, $predicate --> Str) {
    given $kind {
        when 'promise/v1'        { $predicate<promise><authority> }
        when 'implementation/v1' { $predicate<software> }
        when 'reliance/v1'       { $predicate<consumer> }
        default                  { $predicate<recipe> }
    }
}
