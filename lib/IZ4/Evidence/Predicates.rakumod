# Copyright Nige Ltd. Author: Nigel Hamilton.
# What each neutral predicate must carry, and the one check that reads a
# predicate against it.  A field not listed is refused, so a statement
# cannot smuggle a meaning its reader does not know.  The same table is
# published as JSON Schema under schemas/attestations/, and a test keeps
# the two the same.
unit module IZ4::Evidence::Predicates;

use IZ4::Evidence::PromiseRef;

#| For each predicate: its required fields, then its optional ones, each
#| with the kind of value it holds.  'ref' is a PromiseRef, 'sha256' is 64
#| lower-case hex digits, 'time' is a UTC RFC 3339 time.
constant PREDICATE-FIELDS is export = %(
    'promise/v1' => %(
        required => %( promise => 'ref' ),
        optional => %( supersedes_statement_sha256 => 'sha256' ),
    ),
    'implementation/v1' => %(
        required => %( promise => 'ref', software => 'text', revision => 'text', target => 'text' ),
        optional => %( release_sha256 => 'sha256', source => 'source' ),
    ),
    'reliance/v1' => %(
        required => %( consumer => 'text', revision => 'text', local_promise => 'ref', required_promise => 'ref',
                       mapping => 'mapping', implementation_statement_sha256 => 'sha256',
                       provider_sha256 => 'sha256', binding_sha256 => 'sha256' ),
        optional => %(),
    ),
    'verification/v1' => %(
        required => %( claim_sha256 => 'sha256', run_id => 'text', finished_at => 'time', suite_sha256 => 'sha256',
                       environment_sha256 => 'sha256', report_sha256 => 'sha256', checks => 'checks', limitations => 'texts' ),
        optional => %( observed_binding_sha256 => 'sha256', observed_provider_sha256 => 'sha256' ),
    ),
    'withdrawal/v1' => %(
        required => %( reason_code => 'text', effective_at => 'time' ),
        optional => %( replacement_statement_sha256 => 'sha256' ),
    ),
);

#| How a consumer's promise stands to the provider's, always read as the
#| local requirement relative to the provider's promise.
constant MAPPINGS is export = <exact local_stronger local_subset partial related incompatible>;

#| What one named check may report.  Only 'passed' is a pass.
constant CHECK-OUTCOMES is export = <passed failed skipped error>;

constant SOURCE-REQUIRED is export = <repository commit path file_sha256>;
constant SOURCE-OPTIONAL is export = <symbol start_line end_line>;

#| What is wrong with a predicate, or '' when it is the shape its type
#| requires.  The first problem found is the one said.
sub predicate-problem(Str $short, $predicate --> Str) is export {
    my %fields = PREDICATE-FIELDS{$short} // return "'$short' is not a predicate iz4 knows";
    return 'a predicate must be an object' unless $predicate ~~ Associative;
    my @unknown = $predicate.keys.grep({ not is-listed(%fields, $_) });
    return "$short has no field '{@unknown.sort.head}'" if @unknown;
    for %fields<required>.keys.sort -> $name {
        return "$short needs '$name'" unless ($predicate{$name}:exists);
    }
    for $predicate.keys.sort -> $name {
        my $kind = %fields<required>{$name} // %fields<optional>{$name};
        my $why  = value-problem($kind, $predicate{$name});
        return "'$name' $why" if $why;
    }
    return checks-problem($predicate<checks>) if $short eq 'verification/v1';
    '';
}

sub is-listed(%fields, Str $name --> Bool) { (%fields<required>{$name}:exists) || (%fields<optional>{$name}:exists) }

#| What is wrong with one value for its kind, or ''.
sub value-problem(Str $kind, $value --> Str) {
    given $kind {
        when 'ref'     { promise-ref-problem($value) }
        when 'text'    { $value ~~ Str && $value.chars ?? '' !! 'must be a non-empty string' }
        when 'sha256'  { is-sha256($value) ?? '' !! 'must be 64 lower-case hex digits' }
        when 'time'    { is-utc-time($value) ?? '' !! 'must be a UTC time, like 2027-01-01T12:00:00Z' }
        when 'mapping' { $value ~~ Str && $value ∈ MAPPINGS ?? '' !! 'must be one of ' ~ MAPPINGS.join(', ') }
        when 'texts'   { $value ~~ Positional && $value.all ~~ Str ?? '' !! 'must be a list of strings' }
        when 'checks'  { $value ~~ Positional ?? '' !! 'must be a list of checks' }
        when 'source'  { source-problem($value) }
        default        { "has a kind iz4 does not know: $kind" }
    }
}

sub is-sha256($v --> Bool) is export { so $v ~~ Str && $v ~~ / ^ <[0..9 a..f]> ** 64 $ / }

sub is-utc-time($v --> Bool) is export {
    so $v ~~ Str && $v ~~ / ^ \d**4 '-' \d\d '-' \d\d 'T' \d\d ':' \d\d ':' \d\d [ '.' \d+ ]? 'Z' $ / && (try DateTime.new($v)).defined;
}

#| Each check is an object with an id and an outcome; no id twice.
sub checks-problem(@checks --> Str) {
    my %seen;
    for @checks -> $check {
        return 'each check must be an object with id and outcome' unless $check ~~ Associative && $check.keys.sort.List eqv ('id', 'outcome');
        return 'a check id must be a non-empty string' unless $check<id> ~~ Str && $check<id>.chars;
        return "check '{$check<id>}' has an outcome that is not one of " ~ CHECK-OUTCOMES.join(', ') unless $check<outcome> ∈ CHECK-OUTCOMES;
        return "check '{$check<id>}' appears twice" if %seen{$check<id>}++;
    }
    '';
}

sub source-problem($source --> Str) {
    return 'must be an object' unless $source ~~ Associative;
    my @unknown = $source.keys.grep({ $_ ∉ (|SOURCE-REQUIRED, |SOURCE-OPTIONAL) });
    return "has no field '{@unknown.sort.head}'" if @unknown;
    my @missing = SOURCE-REQUIRED.grep({ not ($source{$_}:exists) });
    return "needs '{@missing.head}'" if @missing;
    return "'file_sha256' must be 64 lower-case hex digits" unless is-sha256($source<file_sha256>);
    '';
}
