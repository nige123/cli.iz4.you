# What the gate says to a person: a pass in a line, a held commit said
# short, and the whole table for whoever asks for it.
unit module IZ4::Command::Gate::Screens;

use IZ4::Gate;
use IZ4::Help;
use IZ4::Screen;

#| A pass, as a commit hears it: nothing at all, unless a line would be
#| welcome.  A failing test that holds nobody yet is one line with its fix;
#| a yes that was given is confirmed.  Nothing else is worth an interruption.
sub brief-line(%r --> Str) is export {
    if (%r<vibe> // %r<settling> // {})<failing> {
        my @failed = %r<checks>.grep({ .<outcome> eq 'failed' });
        return @failed.map({
            "✕ {(.<invariants> || ['an invariant']).join(', ')} may be broken: {.<file>} failed. Nothing is held while it is exploring. To fix: make {.<file>} pass."
        }).join("\n") if @failed;
    }
    (%r<approval><status> // '') eq 'valid'
        ?? "✓ iz4: the change to what this promises is agreed, by {%r<approval><approved_by>}."
        !! '';
}

#| A held commit, said short: what was protected, in the promise's own
#| words, and the step that puts it right.  'iz4 gate' has the whole table.
sub hold-screen(%r, $doc --> Screen) is export {
    my $enforced = %r<mode> eq 'enforce';
    my $domain = ($doc andthen .domain) // '';
    my sub short(Str $id) { $domain ne '' && $id.ends-with(".$domain") ?? $id.substr(0, * - $domain.chars - 1) !! $id }
    my @failed = %r<checks>.grep({ .<outcome> eq 'failed' });
    my @unrun  = %r<checks>.grep({ .<outcome> eq any(<timeout unassessed>) });
    my @words  = proposal-lines(%( changes => %r<changes>, protections => %r<protections>.grep({ .<kind> ∉ @QUIET-PROTECTION-KINDS }).List ));
    my ($why, @body);
    given %r<outcome> {
        when 'blocked' {
            if @failed {
                my @ids = @failed.map({ |.<invariants> }).unique;
                $why = @ids == 1 ?? "the test for {short(@ids[0])} failed" !! "the tests for {+@ids} promises failed";
                mark-solid(%( @ids.map({ $_ => 'broken' }) ));
                my $w = @ids.map({ short($_).chars }).max // 0;
                for @failed -> %c {
                    for |(%c<invariants> || ['(no invariant named)']) -> $id {
                        my $inv = $doc.defined ?? (try $doc.invariant($id)) !! Nil;
                        @body.push: sprintf('  %s %-*s  %s', mark-shown($id), $w, short($id), ($inv andthen .text) // '');
                        @body.push: ' ' x ($w + 6) ~ "{%c<file>} failed" ~ (%c<detail> ?? ": {%c<detail>}" !! '');
                    }
                }
            }
            else { $why = 'the IZ4 itself needs putting right'; @body = @words.map({ "  $_" }) }
        }
        when 'agreement-required' {
            $why = ($enforced ?? 'it changes ' !! 'this changes ')
                ~ (%r<changes> ?? 'what the software promises, and that is yours to decide'
                               !! 'a test that protects a promise, and whether it still protects is yours to say');
            @body = @words.map({ "  $_" });
            @body.push: "  the approval on file does not cover it: {%r<approval><reasons>.join('; ')}" if (%r<approval><status> // '') eq 'invalid';
        }
        default {
            $why = 'a check could not run, so nothing can be said to hold';
            @body = @unrun.map({ "  ? {.<file>} {.<outcome>}" ~ (.<detail> ?? ": {.<detail>}" !! '') });
            @body.append: %r<notes>.map({ "  $_" });
        }
    }
    my $sc = Screen.new(:heading(($enforced ?? 'iz4 kept this commit back: ' !! 'iz4 noticed: ') ~ $why ~ '.'));
    $sc.lines(|@body) if @body;
    # one step is one line: the reason in brackets was said above
    my @steps = %r<next>.map({ .split(/\h ** 3..*/)[0] });
    @steps[0] ~= '   (a person, at a terminal)' if @steps && @steps[0] eq 'iz4 approve';
    if @steps == 1 { $sc.lines(pretty("next:  @steps[0]"), |('       then commit again' if $enforced)) }
    elsif @steps   { $sc.steps(@steps, |(:then('commit') if $enforced)) }
    $sc.doc = %r;
    $sc;
}

#| The gate's answer for a person, on the screen layer: the outcome in the
#| title; each protected invariant by name with its mark, then the test
#| that showed it; what changed, the approval and the mode as a table;
#| the next steps; and, when everything held, a line that says so.
#| A pass, as a person who typed 'iz4 gate' needs it: one line that says
#| what changed and what was checked, then each change in its own words.
#| It never says a check passed that did not run.  Nil when the screen
#| has more to say than one line can hold.
sub gate-pass-screen(%r, Str :$what = 'the staged change' --> Screen) is export {
    return Screen unless %r<outcome> eq 'pass';
    my @c = |(%r<checks> // ());
    return Screen if @c.grep({ .<outcome> ne 'passed' });
    # something a person should look at, or a yes already given: the whole screen says it
    return Screen if %r<touches> || (%r<approval><status> // 'missing') ne 'missing' && (%r<changes> || %r<protections>);
    return Screen if !%r<vibe> && (%r<changes> || %r<protections>.grep({ .<kind> ∉ @QUIET-PROTECTION-KINDS }));
    my $present = %r<iz4><candidate_present> || %r<iz4><base_present>;
    my @quiet = %r<protections>.grep({ .<kind> ∈ @QUIET-PROTECTION-KINDS });
    my @loud  = %r<protections>.grep({ .<kind> ∉ @QUIET-PROTECTION-KINDS });
    my $nc = +%r<changes>; my $np = +@loud;
    my $sc = Screen.new(:command<gate>, :context($what));
    my $changed = !$present ?? 'nothing is committed to here'
        !! $nc || $np ?? "{$nc} change{$nc == 1 ?? '' !! 's'} to what it promises" ~ ($np ?? ", {$np} to a protection" !! '') ~ ", still exploring, so nothing waits for a yes"
        !! 'no commitment or protection changed';
    my $checked = !$present ?? ''
        !! @c == 0 ?? 'no test names an invariant, so no check was run'
        !! @c == 1 ?? 'the 1 protecting test passed'
        !! "all {+@c} protecting tests passed";
    # an IZ4 or a protecting test edited but not staged was not judged: say so beside the pass,
    # and when nothing at all is staged, say that nothing was judged in place of a pass
    my @un = |(%r<unstaged> // ());
    my $nothing-staged = (%r<selection> // '') eq 'staged' && (%r<candidate> // '') eq (%r<base> // 'none');
    if @un && $nothing-staged {
        $sc.lines(pretty("  ? nothing judged: nothing is staged, and {unstaged-words(@un)}"));
    }
    elsif @un && !$present {
        # no IZ4 in what is staged or in what was committed, and one waits in the working tree
        $sc.lines(pretty("  ? nothing judged: {unstaged-words(@un)}"));
    }
    else {
        $sc.lines(pretty("  ✓ pass: $changed" ~ ($checked ?? "; $checked" !! '')),
                  |(@un ?? (pretty("  ? not judged: {unstaged-words(@un)}"),) !! ()));
    }
    $sc.next(["git add {@un.join(' ')}   then iz4 gate again"]) if @un;
    if $present && ($nc || $np) {
        $sc.lines(|proposal-lines(%( changes => %r<changes>, protections => @loud.List )).map({ "  $_" }));
    }
    $sc.lines(|%r<notes>.map({ pretty("note: $_") })) if %r<notes>;
    $sc.doc = %r;
    $sc;
}

sub gate-screen(%r, Str :$again, Str :$domain = '', :@order, Str :$what = 'the staged change' --> Screen) is export {
    my %why =
        pass => 'no commitment or protection changed, and every check that could run passed',
        'agreement-required' => 'this changes what the software promises, so it waits for your yes',
        blocked => 'something here needs putting right first; a yes cannot stand in for it',
        unassessed => 'a check could not be run, so this is not a pass';
    my $sc = Screen.new(:command<gate>, :context($what));
    my $present = %r<iz4><candidate_present> || %r<iz4><base_present>;
    if $present && %r<checks> {
        # one row per invariant, the name first, then the test that showed it
        # in the order the IZ4 writes them, as status shows them
        my %at = @order.antipairs;
        my @rows = %r<checks>.map(-> %c { |(%c<invariants> || ['(no invariant named)']).map({ %( id => $_, check => %c ) }) })
                             .sort({ %at{.<id>} // Inf });
        my %state = @rows.map({ .<id> => (.<check><outcome> eq 'passed' ?? 'held' !! .<check><outcome> eq 'failed' ?? 'broken' !! 'unknown') });
        mark-solid(%state);
        my sub short(Str $id) { $domain ne '' && $id.ends-with(".$domain") ?? $id.substr(0, * - $domain.chars - 1) !! $id }
        my $w = @rows.map({ short(.<id>).chars }).max;
        $sc.lines(|@rows.map(-> %row {
            my %c = %row<check>;
            sprintf('  %s %-*s  %s', mark-shown(%row<id>), $w, short(%row<id>), "{%c<file>} {%c<outcome>}" ~ (%c<detail> ?? ": {%c<detail>}" !! ''))
        }));
        $sc.lines(pretty('  ' ~ marks-legend())) if pretty-on();
    }
    elsif $present { $sc.lines('  · no test names an invariant, so no check was run') }
    my @table;
    # a pass with changes is a pass because what changed is exploring: say that, never 'nothing changed'
    my $changed = so (%r<changes> || %r<protections>.grep({ .<kind> ∉ @QUIET-PROTECTION-KINDS }));
    my $because = %r<outcome> eq 'pass' && $changed
        ?? 'what changed is exploring, so nothing waits for a yes, and every check that could run passed'
        !! %why{%r<outcome>} // '';
    @table.push: ['outcome', "{%r<outcome>}: $because"];
    if $present {
        my %p = changes => %r<changes>, protections => %r<protections>.grep({ .<kind> ∉ @QUIET-PROTECTION-KINDS }).List;
        my @pl = proposal-lines(%p);
        my $nc = +%r<changes>; my $np = +%r<protections>.grep({ .<kind> ∉ @QUIET-PROTECTION-KINDS });
        @table.push: ['commitments', $nc || $np ?? "{$nc} change{$nc == 1 ?? '' !! 's'} to what it promises, {$np} to a protection" !! 'unchanged'];
        given %r<approval><status> {
            when 'valid'   { @table.push: ['approval', "valid ({%r<approval><level>}) by {%r<approval><approved_by>} at {%r<approval><approved_at>}" ~ (%r<approval><reasons> ?? "; {%r<approval><reasons>.join('; ')}" !! '')] }
            when 'invalid' { @table.push: ['approval', "invalid - {%r<approval><reasons>.join('; ')}"] }
            when 'missing' { @table.push: ['approval', 'none for this candidate tree'] }
        }
        @table.push: ['touches', "{%r<touches>.map(*.<id>).join(', ')} (by their own words, for a person to look at, not a finding)"] if %r<touches>;
        @table.push: ['not judged', unstaged-words(%r<unstaged>.List)] if %r<unstaged>;
        my $b = %r<base> eq 'none' ?? 'no base (initial)' !! "{%r<base_ref>} {%r<base>.substr(0, 12)}";
        @table.push: ['compared', "{%r<candidate_ref>} {%r<candidate>.substr(0, 12)} against $b"];
        @table.push: ['mode', %r<mode> eq 'enforce' ?? "enforce: exit {%r<exit_code>}" !! 'advisory: refuses nothing; --enforce makes the outcome the exit code'];
        $sc.rows(@table.map({ .[0] => .[1] }));
        # what each change is, under the table that counts them
        $sc.lines(|@pl.map({ "  $_" }), |%r<protections>.grep({ .<kind> ∈ @QUIET-PROTECTION-KINDS }).map({ "  ({.<detail>})" }).unique);
    }
    else { $sc.rows(@table.map({ .[0] => .[1] })) }
    my @notes = |%r<notes>.map({ "note: $_" });
    with %r<vibe> { @notes.push: "exploring: every invariant of the project's own may still change freely, so nothing here waits for a yes ({.<changes>} changed, {.<failing>} test{.<failing> == 1 ?? '' !! 's'} failing). 'iz4 establish NAME' when one is agreed." }
    $sc.lines(|@notes.map({ pretty($_) })) if @notes;
    $sc.steps(%r<next>, :then($again)) if %r<next>;
    # when every check held and nothing it promises changed, say so plainly, last
    my @c = |(%r<checks> // ());
    if %r<outcome> eq 'pass' && @c && @c.all<outcome> eq 'passed' && !%r<vibe> {
        $sc.note("All held: {+@c} of {+@c} protecting test{@c == 1 ?? '' !! 's'} passed, and no commitment changed.");
    }
    $sc.doc = %r;
    $sc;
}
