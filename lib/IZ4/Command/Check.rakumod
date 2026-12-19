# iz4 check: a checklist of file facts, each with the step that clears it.
#
# A tick for what is true, a cross with its remedy for what is not, and for
# every cross the next step that clears it, listed in order at the end.
# Whether the software keeps its invariants is never a tick: a checker
# cannot know, so it says so.
unit module IZ4::Command::Check;

use IZ4::Settings;
use IZ4;
use IZ4::Intent::Document;
use IZ4::CLI::Help;
use IZ4::CLI::Screen;
use IZ4::Gate::Evidence;
use IZ4::Agents::Integrations;
use IZ4::CLI::Talk;

#| One line of the checklist.
class Finding {
    has Str $.glyph;          # ✓ true, ✗ not true, ? cannot be known
    has Str $.line;
    has Str $.next = '';      # the step that clears a cross; several as lines

    method is-fault(--> Bool) { $!glyph eq FAILED-MARK }

    #| As a record says it: pass, fail or uncertain.
    method verdict(--> Str) {
        given $!glyph {
            when (DONE-MARK)   { 'pass' }
            when (FAILED-MARK) { 'fail' }
            default            { 'uncertain' }
        }
    }
}

sub tick(Str $line --> Finding)                  { Finding.new(:glyph(DONE-MARK), :$line) }
sub fault(Str $line, Str $next = '' --> Finding) { Finding.new(:glyph(FAILED-MARK), :$line, :$next) }
sub unknowable(Str $line --> Finding)            { Finding.new(:glyph(UNSURE-MARK), :$line) }

sub check-command(Str $file?, Bool :$strict = False, Bool :brief($brief-flag) = False) is export {
    my $path = resolve-target($file);
    my $name = display-name($path);
    my $doc  = check-doc($path);
    my $sc   = Screen.new(:command<check>, :context($name));
    $sc.lines(|$doc.report(:$name));

    my @findings = |facts-about-the-file($doc), named-or-not($doc), |evidence-for-each($doc, $path),
                   |agent-entry-points($path), what-no-checker-can-know($doc);
    $sc.lines(|@findings.map({ pretty(mark(.glyph) ~ ' ' ~ .line) }));   # at the margin: t/invariant-9 reads each tick as a line
    $sc.note('checked: file facts only; a passing check never means the system is safe, '
      ~ 'harmless, or keeps its invariants');

    my @next = next-steps($doc, @findings);
    $sc.steps(@next, :then($strict ?? 'iz4 check --strict' !! 'iz4 check'));
    record-the-findings($sc, @findings, @next);

    my $crosses = +@findings.grep(*.is-fault);
    my $passed  = so $doc.ok && !($strict && $crosses);
    say-the-verdict($sc, $doc, :$name, :$crosses, :$passed);
    print $sc.render(form-of(:brief(brief-wanted($brief-flag))));
    $passed ?? 0 !! 1;
}

# ------------------------------------------------------------ the findings

#| Its structure, its two answers and the foundation.
sub facts-about-the-file(IZ4::Intent::Document $doc --> List) {
    my $errors = +$doc.errors;
    my $warns  = +$doc.warnings;
    my $structure = $errors
        ?? fault("structure: {counted($errors, 'error')} above - fix each line listed")
        !! tick("structure: valid" ~ ($warns ?? " ({counted($warns, 'warning')} above)" !! ''));
    my $for-what = ($doc.for-what // '') ne ''
        ?? tick("IS FOR WHAT: {short($doc.for-what)}")
        !! fault("IS FOR WHAT: missing - what is this for? ('iz4 add for-what ...')", 'iz4 add for-what "what it is for"');
    my $for-who = ($doc.for-who // '') ne ''
        ?? tick("IS FOR WHO: {short($doc.for-who)}")
        !! fault("IS FOR WHO: missing - who is this for? ('iz4 add for-who ...')", 'iz4 add for-who "who it is for"');
    my $foundation = $doc.foundation-intact
        ?? tick($doc.foundation-status)
        !! fault($doc.foundation-status, 'iz4 foundation restore');
    ($structure, $for-what, $for-who, $foundation);
}

#| Whether every invariant of its own has a name.
sub named-or-not(IZ4::Intent::Document $doc --> Finding) {
    my $count   = $doc.invariants.elems;
    my $unnamed = +$doc.unnamed-invariants;
    return fault("invariants: $unnamed of $count unnamed - every invariant has a name") if $unnamed;
    return tick("invariants: none of your own yet, which is a fine start ('iz4 add' helps you find one)") unless $count;
    tick("invariants: $count of your own, named" ~ ($doc.namespace ?? " under {$doc.namespace}" !! ''));
}

#| Evidence: a test that names the invariant.  Named is a test; scaffolded
#| is the born-red placeholder; drafted awaits a person's review; none is
#| none.
sub evidence-for-each(IZ4::Intent::Document $doc, IO::Path $path --> List) {
    my $count = $doc.invariants.elems;
    return () unless $count;
    my %evidence = evidence-for($doc, $path.parent);
    return (still-settling($doc, %evidence),) if $doc.vibe;

    my %state = %evidence<state>;
    my %files = %evidence<files>;
    my sub those-with(Str $state) {
        %state.pairs.grep(*.value eq $state).map(*.key).sort({ $_ ~~ /^ \d+ $/ ?? (0, +$_, '') !! (1, 0, $_) })
    }
    my @scaffolded = those-with('scaffolded');
    my @drafted    = those-with('drafted');
    my @none       = those-with('none');
    my $named      = +%state.values.grep(* eq 'named');
    return (tick("evidence: every invariant is named by a test ($named of $count)"),)
        unless @none || @scaffolded || @drafted;

    (|(only-a-scaffold(@scaffolded, %files) if @scaffolded),
     |(only-a-draft(@drafted, %files)       if @drafted),
     |(no-test-at-all(@none)                if @none)).List;
}

#| Still settling: say where things stand in a line, and ask for nothing.
sub still-settling(IZ4::Intent::Document $doc, %evidence --> Finding) {
    my $count = $doc.invariants.elems;
    my $named = +$doc.invariants.grep({ .id.defined && (%evidence<state>{.id} // '') eq 'named' });
    tick("exploring: $count settling, $named with a test. Nothing waits on you; 'iz4 establish NAME' when a promise is agreed.");
}

sub has-or-have(@ids --> Str) { @ids == 1 ?? 'has' !! 'have' }

sub only-a-scaffold(@ids, %files --> Finding) {
    fault("evidence: {@ids.join(', ')} {has-or-have(@ids)} only a scaffold - write the assertion in {%files{@ids[0]}[0]}"
              ~ (@ids > 1 ?? ' and the others' !! ''),
          @ids.map({ "write the assertion for $_ in {%files{$_}[0]}" }).join("\n"));
}

sub only-a-draft(@ids, %files --> Finding) {
    fault("evidence: {@ids.join(', ')} {has-or-have(@ids)} an agent-drafted test awaiting review - read {%files{@ids[0]}[0]}"
              ~ (@ids > 1 ?? ' and the others' !! '') ~ ", run it, make sure it can fail, then delete its first line",
          @ids.map({ "review {%files{$_}[0]} ($_): run it, make sure it can fail, then delete its first line" }).join("\n"));
}

sub no-test-at-all(@ids --> Finding) {
    fault("evidence: {@ids.join(', ')} {has-or-have(@ids)} no test naming {@ids == 1 ?? 'it' !! 'them'} - 'iz4 test' scaffolds one",
          "iz4 test {@ids.join(' ')}");
}

#| The files that tell an agent about the IZ4, for a repository's root IZ4.
sub agent-entry-points(IO::Path $path --> List) {
    return () unless $path.basename eq ROOT-NAME;
    my $root   = $path.parent;
    my %status = agent-status($path, :$root)<integrations>;
    expected-integrations(:$root).map(-> $file {
        my $status = %status{$file};
        my $line   = integration-line($file, $status, :reason($status eq 'stale' ?? stale-reason($root.add($file)) !! ''));
        $status eq 'current' ?? tick($line) !! fault($line, integration-next($file, $status));
    }).List;
}

sub what-no-checker-can-know(IZ4::Intent::Document $doc --> Finding) {
    my $count = $doc.invariants.elems;
    unknowable("the system keeps its invariants (the foundation" ~ ($count ?? " and its own $count" !! '') ~ "): uncertain - a checker cannot verify "
        ~ "natural-language invariants; review consequential changes against 'iz4 invariants'");
}

# ------------------------------------------------------------ what follows from them

#| The next steps, each once, in the order that clears the most first:
#| the structural fixes in line order, then each fault in checklist order.
sub next-steps(IZ4::Intent::Document $doc, @findings --> List) {
    my @next = $doc.fixes;
    for @findings.grep({ .is-fault && .next ne '' }).map({ |.next.lines }) -> $step {
        @next.push($step) unless @next.first(* eq $step).defined;
    }
    @next.List;
}

#| The records: pass|fail|uncertain, what, the detail; then each next step.
sub record-the-findings(Screen $sc, @findings, @next) {
    for @findings -> $finding {
        my ($what, $detail) = $finding.line.split(': ', 2);
        $sc.record($finding.verdict, $what, $detail // '');
    }
    $sc.record('next', $_) for @next;
}

#| The last word.  With --strict, for a gate, a cross is a failure.
sub say-the-verdict(Screen $sc, IZ4::Intent::Document $doc, Str :$name!, Int :$crosses!, Bool :$passed!) {
    return $sc.note("OK $name" ~ ($crosses ?? " ($crosses to remedy above)" !! '')) if $passed;
    return $sc.note("NOT YET $name: $crosses to remedy above (--strict) - do the next steps above, then 'iz4 check --strict' again")
        if $doc.ok;
    $sc.lines("NOT YET $name: {counted(+$doc.errors, 'error')} - do the next steps above, then 'iz4 check' again");
}
