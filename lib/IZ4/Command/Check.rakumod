# iz4 check: a checklist of file facts, each with the step that clears it.
unit module IZ4::Command::Check;

use IZ4;
use IZ4::Help;
use IZ4::Screen;
use IZ4::Evidence;
use IZ4::Integrations;
use IZ4::CLI::Talk;

sub check-command(Str $file?, Bool :$strict = False, Bool :brief($brief-flag) = False) is export {
    my $brief = brief-wanted($brief-flag);
    my $path = resolve-target($file);
    my $name = display-name($path);
    my $doc  = check-doc($path);
    my $sc   = Screen.new(:command<check>, :context($name));
    $sc.lines(|$doc.report(:$name));

    # A checklist of file facts: a tick for what is true, a cross with
    # its remedy for what is not, and for every cross the next step
    # that clears it, listed in order at the end.  Whether the software
    # keeps its invariants is never a tick: a checker cannot know, so it
    # says so.
    my @rows;                      # (glyph, line, next step or '')
    my @next = $doc.fixes;         # the structural fixes come first, in line order
    my $errors = +$doc.errors;
    my $warns  = +$doc.warnings;
    @rows.push: ($errors == 0 ?? '✓' !! '✗',
        $errors == 0
            ?? "structure: valid" ~ ($warns ?? " ($warns warning{$warns == 1 ?? '' !! 's'} above)" !! '')
            !! "structure: $errors error{$errors == 1 ?? '' !! 's'} above - fix each line listed", '');
    @rows.push: $doc.for-what.defined && $doc.for-what ne ''
        ?? ('✓', "IS FOR WHAT: {short($doc.for-what)}", '')
        !! ('✗', "IS FOR WHAT: missing - what is this for? ('iz4 add for-what ...')", 'iz4 add for-what "what it is for"');
    @rows.push: $doc.for-who.defined && $doc.for-who ne ''
        ?? ('✓', "IS FOR WHO: {short($doc.for-who)}", '')
        !! ('✗', "IS FOR WHO: missing - who is this for? ('iz4 add for-who ...')", 'iz4 add for-who "who it is for"');
    @rows.push: ($doc.foundation-intact ?? '✓' !! '✗', $doc.foundation-status, $doc.foundation-intact ?? '' !! 'iz4 foundation restore');

    my sub lbl($id) { $id }
    my sub lbls(@ids) { @ids.join(', ') }

    my $count = $doc.invariants.elems;
    my $unnamed = +$doc.unnamed-invariants;
    if $unnamed {
        @rows.push: ('✗', "invariants: $unnamed of $count unnamed - every invariant has a name", '');
    }
    elsif $count {
        my $ns = $doc.namespace;
        @rows.push: ('✓', "invariants: $count of your own, named" ~ ($ns ?? " under $ns" !! ''), '');
    }
    else {
        @rows.push: ('✓', "invariants: none of your own yet, which is a fine start ('iz4 add' helps you find one)", '');
    }
    if $count && $doc.vibe {
        # still settling: say where things stand in a line, and ask for nothing
        my %ev    = evidence-for($doc, $path.parent);
        my $named = $doc.invariants.grep({ .id.defined && (%ev<state>{.id} // '') eq 'named' }).elems;
        @rows.push: ('✓', "exploring: $count settling, $named with a test. Nothing waits on you; 'iz4 establish NAME' when a promise is agreed.", '');
    }
    elsif $count {
        # evidence: a test that names the invariant.  Named is a test;
        # scaffolded is the born-red placeholder; none is none.
        my %ev = evidence-for($doc, $path.parent);
        my sub in-order(@ids) { @ids.sort({ $_ ~~ /^ \d+ $/ ?? (0, +$_, '') !! (1, 0, $_) }) }
        my @none = in-order(%ev<state>.pairs.grep(*.value eq 'none').map(*.key));
        my @scaf = in-order(%ev<state>.pairs.grep(*.value eq 'scaffolded').map(*.key));
        my $named = %ev<state>.values.grep(* eq 'named').elems;
        my @draft = in-order(%ev<state>.pairs.grep(*.value eq 'drafted').map(*.key));
        @rows.push: ('✗', "evidence: {lbls(@scaf)} ha{@scaf == 1 ?? 's' !! 've'} only a scaffold - write the assertion in {%ev<files>{@scaf[0]}[0]}" ~ (@scaf > 1 ?? ' and the others' !! ''),
            @scaf.map({ "write the assertion for {lbl($_)} in {%ev<files>{$_}[0]}" }).join("\n"))
            if @scaf;
        @rows.push: ('✗', "evidence: {lbls(@draft)} ha{@draft == 1 ?? 's' !! 've'} an agent-drafted test awaiting review - read {%ev<files>{@draft[0]}[0]}" ~ (@draft > 1 ?? ' and the others' !! '') ~ ", run it, make sure it can fail, then delete its first line",
            @draft.map({ "review {%ev<files>{$_}[0]} ({lbl($_)}): run it, make sure it can fail, then delete its first line" }).join("\n"))
            if @draft;
        @rows.push: ('✗', "evidence: {lbls(@none)} ha{@none == 1 ?? 's' !! 've'} no test naming {@none == 1 ?? 'it' !! 'them'}" ~ (" - 'iz4 test' scaffolds one"),
            "iz4 test {@none.join(' ')}")
            if @none;
        @rows.push: ('✓', "evidence: every invariant is named by a test ($named of $count)", '') unless @none || @scaf || @draft;
    }

    if $path.basename eq (ROOT-NAME) {
        my $root = $path.parent;
        my %s    = agent-status($path, :$root);
        for expected-integrations(:$root) -> $i {
            my $status = %s<integrations>{$i};
            @rows.push: ($status eq 'current' ?? '✓' !! '✗',
                integration-line($i, $status, :reason($status eq 'stale' ?? stale-reason($root.add($i)) !! '')),
                $status eq 'current' ?? '' !! integration-next($i, $status));
        }
    }

    @rows.push: ('?', "the system keeps its invariants (the foundation" ~ ($count ?? " and its own $count" !! '') ~ "): uncertain - a checker cannot verify "
        ~ "natural-language invariants; review consequential changes against 'iz4 invariants'", '');

    $sc.lines(|@rows.map({ pretty(mark(.[0]) ~ ' ' ~ .[1]) }));   # at the margin: t/invariant-9 reads each tick as a line
    $sc.note('checked: file facts only; a passing check never means the system is safe, '
      ~ 'harmless, or keeps its invariants');
    my $crosses = @rows.grep({ .[0] eq '✗' }).elems;

    # The next steps, each once, in the order that clears the most first:
    # structure, then each cross in checklist order, then a check again.
    for @rows.grep({ .[0] eq '✗' && .[2] ne '' }).map({ .[2].lines }).flat -> $step {
        @next.push($step) unless @next.first(* eq $step).defined;
    }
    $sc.steps(@next, :then($strict ?? 'iz4 check --strict' !! 'iz4 check'));
    # the records: pass|fail|uncertain, what, the detail; then each next step
    for @rows -> ($g, $line, $) {
        my ($what, $detail) = $line.split(': ', 2);
        $sc.record($g eq '✓' ?? 'pass' !! $g eq '✗' ?? 'fail' !! 'uncertain', $what, $detail // '');
    }
    $sc.record('next', $_) for @next;
    my $form = form-of(:brief($brief));
    if $doc.ok && !($strict && $crosses) {
        $sc.note("OK $name" ~ ($crosses ?? " ($crosses to remedy above)" !! ''));
        print $sc.render($form);
        0;
    }
    elsif $doc.ok {
        # --strict, for a gate: a cross is a failure, and the verdict says so last
        $sc.note("NOT YET $name: $crosses to remedy above (--strict) - do the next steps above, then 'iz4 check --strict' again");
        print $sc.render($form);
        1;
    }
    else {
        $sc.lines("NOT YET $name: $errors error{$errors == 1 ?? '' !! 's'} - do the next steps above, then 'iz4 check' again");
        print $sc.render($form);
        1;
    }
}
