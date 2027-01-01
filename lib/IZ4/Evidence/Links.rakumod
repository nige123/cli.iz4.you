# Copyright Nige Ltd. Author: Nigel Hamilton.
# Links between a promise and the software around it, read from an
# evidence pack: what implements the promise and who relies on it, each
# with the standing its evidence earns.  A claim keeps its place when its
# evidence is missing or fails; only its standing changes.  A pass counts
# as evidenced only when every signature behind it was checked against a
# key the person trusts; until then it is 'unchecked', and says so.
unit module IZ4::Evidence::Links;

use IZ4::Evidence::Statement;
use IZ4::Evidence::PromiseRef;
use IZ4::Evidence::Pack;

#| Mappings a reliance may pass on: the consumer's promise asks the same,
#| or less.  Any other mapping needs a person to judge it first.
constant PASSING-MAPPINGS is export = <exact local_subset>;

#| One link, and what its evidence establishes.
class Link is export {
    has Str $.kind;                   # implementation | reliance
    has Str $.statement-sha256;
    has     %.claim;                  # the predicate as claimed
    has Str $.standing is rw = 'declared';
    has Str @.reasons;
    has     %.latest-report is rw;    # the newest verification of it, when there is one

    method because(Str $code) { @!reasons.push($code) unless $code ∈ @!reasons; self }

    method Hash(--> Hash) {
        my %h = kind => $!kind, statement_sha256 => $!statement-sha256, standing => $!standing, reasons => @!reasons.Array;
        %h ,= self.who;
        %h<checks>     = %!latest-report<checks> if %!latest-report;
        %h<checked_at> = %!latest-report<finished_at> if %!latest-report;
        %h;
    }

    method who(--> Hash) {
        return %( software => %!claim<software>, revision => %!claim<revision>, target => %!claim<target> ) if $!kind eq 'implementation';
        %( consumer => %!claim<consumer>, revision => %!claim<revision>, local_promise => %!claim<local_promise><invariant_id>,
           mapping => %!claim<mapping>, provider_sha256 => %!claim<provider_sha256> );
    }
}

class PackIndex { ... }

#| The links of one promise, by its whole PromiseRef, among a pack's
#| findings.  Statements about another revision of the same promise are
#| counted, never mixed in: evidence about one wording says nothing of
#| another.
sub links-of(%ref, @findings --> Hash) is export {
    my @read  = @findings.grep({ .status ne 'rejected' && .statement.defined });
    my $index = PackIndex.new(findings => @read);
    my @implementations = @read.grep({ $index.kind-of($_) eq 'implementation/v1' && same-ref(.statement<predicate><promise>, %ref) })
                               .map({ judge-implementation($_, $index) });
    my @reliance = @read.grep({ $index.kind-of($_) eq 'reliance/v1' && same-ref(.statement<predicate><required_promise>, %ref) })
                        .map({ judge-reliance($_, $index) });
    %( promise => %ref, implemented_by => @implementations».Hash.Array, relied_on_by => @reliance».Hash.Array,
       other_revisions => other-revisions(%ref, @read, $index) );
}

#| Two references are the same promise only when all six strings agree.
sub same-ref($a, %b --> Bool) is export {
    $a ~~ Associative && so PROMISE-REF-FIELDS.map({ ($a{$_} // '') eq (%b{$_} // '') }).all;
}

#| Statements about the same promise by name in a different revision.
sub other-revisions(%ref, @read, $index --> Int) {
    @read.grep({ my $p = $index.promise-named-by($_); $p.defined && $p<invariant_id> eq %ref<invariant_id> && !same-ref($p, %ref) }).elems;
}

# -------------------------------------------------------------- judging

sub judge-implementation(Finding $f, $index --> Link) {
    my $link = Link.new(kind => 'implementation', statement-sha256 => $f.statement-sha256, claim => $f.statement<predicate>);
    return $link.because('WITHDRAWN').&{ .standing = 'withdrawn'; $_ } if $index.is-withdrawn($f);
    my $report = $index.newest-report-on($f);
    settle-by-report($link, $report, signed => $index.all-signed($f, $report));
}

sub judge-reliance(Finding $f, $index --> Link) {
    my %r    = $f.statement<predicate>;
    my $link = Link.new(kind => 'reliance', statement-sha256 => $f.statement-sha256, claim => %r);
    return $link.because('WITHDRAWN').&{ .standing = 'withdrawn'; $_ } if $index.is-withdrawn($f);
    my $provider = $index.statement(%r<implementation_statement_sha256>);
    return $link.because('MISSING_SUBJECT').&{ .standing = 'broken'; $_ } unless provider-matches($provider, %r);
    my $report = $index.newest-report-on($f);
    return $link.because('BINDING_MISMATCH').&{ .standing = 'failed'; $_ } if $report && !observed-what-was-bound($report, %r);
    settle-by-report($link, $report, signed => $index.all-signed($f, $report, $provider));
    held-for-review($link, %r<mapping>);
}

#| The reliance names an implementation this pack holds, about the same
#| provider bytes it says it binds.
sub provider-matches($provider, %r --> Bool) {
    $provider.defined && $provider.subject eq %r<provider_sha256>;
}

#| A report on reliance must have seen, in the protected build, the very
#| binding and provider the claim names.
sub observed-what-was-bound($report, %r --> Bool) {
    my %p = $report.statement<predicate>;
    (%p<observed_binding_sha256> // '') eq %r<binding_sha256> && (%p<observed_provider_sha256> // '') eq %r<provider_sha256>;
}

#| A mapping other than exact or local_subset never passes on its own.
sub held-for-review(Link $link, Str $mapping --> Link) {
    return $link if $mapping ∈ PASSING-MAPPINGS;
    return $link unless $link.standing eq any('evidenced', 'unchecked');
    $link.standing = 'needs-review';
    $link.because('MAPPING_NEEDS_REVIEW');
}

#| What the newest report on a claim makes of it.  A failure is shown
#| whoever signed it: a failure is never hidden.
sub settle-by-report(Link $link, $report, Bool :$signed --> Link) {
    return $link.because('DECLARED_ONLY') without $report;
    my @outcomes = $report.statement<predicate><checks>.map(*<outcome>);
    $link.latest-report = $report.statement<predicate>;
    $link.standing = do {
        when !@outcomes                                { $link.because('NO_CHECKS');        'incomplete' }
        when 'failed' ∈ @outcomes || 'error' ∈ @outcomes { $link.because('CHECK_FAILED');   'failed' }
        when 'skipped' ∈ @outcomes                     { $link.because('CHECK_SKIPPED');    'incomplete' }
        when !$signed                                  { $link.because('UNKNOWN_AUTHORITY'); 'unchecked' }
        default                                        { 'evidenced' }
    };
    $link;
}

# -------------------------------------------------------------- the pack, indexed

#| A pack's statements, found by digest, by what they are about, and by
#| what withdraws them.
class PackIndex {
    has Finding @.findings;
    has %!by-statement;

    submethod TWEAK { %!by-statement = @!findings.map({ .statement-sha256 => $_ }) }

    method kind-of(Finding $f --> Str) { predicate-short($f.statement<predicateType> // '') // '' }

    method statement(Str $sha --> Finding) { %!by-statement{$sha // ''} // Finding }

    method promise-named-by(Finding $f) {
        given self.kind-of($f) {
            when 'implementation/v1' { $f.statement<predicate><promise> }
            when 'reliance/v1'       { $f.statement<predicate><required_promise> }
            default                  { Any }
        }
    }

    #| Withdrawn by a withdrawal/v1 whose subject is the claim's own bytes.
    method is-withdrawn(Finding $f --> Bool) {
        so @!findings.first({ self.kind-of($_) eq 'withdrawal/v1' && .subject eq $f.statement-sha256 });
    }

    #| Reports on a claim: about the same subject, naming the claim.  The
    #| newest by when it finished; a tie that disagrees cannot be ordered.
    method newest-report-on(Finding $f) {
        my @reports = @!findings.grep({ self.kind-of($_) eq 'verification/v1' && .statement<predicate><claim_sha256> eq $f.statement-sha256 && .subject eq $f.subject });
        @reports.sort({ .statement<predicate><finished_at> }).tail // Nil;
    }

    method all-signed(*@findings --> Bool) { so @findings.grep(*.defined).map(*.status).all eq 'valid' }
}
