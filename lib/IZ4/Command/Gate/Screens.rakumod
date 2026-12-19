# What the gate says to a person: a pass in a line, a held commit said
# short, and the whole table for whoever asks for it.
unit module IZ4::Command::Gate::Screens;

use IZ4::Settings;
use IZ4::Gate;
use IZ4::CLI::Help;
use IZ4::CLI::Screen;
use IZ4::CLI::Talk;
use IZ4::CLI::Naming;

# A protection that only gained checks, or moved, is said quietly or not
# at all; the others are the ones a person is asked about.
sub loud-protections(%gate --> List)  { %gate<protections>.grep({ .<kind> ∉ @QUIET-PROTECTION-KINDS }).List }
sub quiet-protections(%gate --> List) { %gate<protections>.grep({ .<kind> ∈ @QUIET-PROTECTION-KINDS }).List }

#| Each change to what the software promises, and to what protects it, in
#| a line of its own.
sub what-changed-in-words(%gate --> List) {
    proposal-lines(%( changes => %gate<changes>, protections => loud-protections(%gate) ));
}

sub failed-checks(%gate --> List) { %gate<checks>.grep({ .<outcome> eq 'failed' }).List }

#| Whether an IZ4 is part of what is being compared at all.
sub an-iz4-is-here(%gate --> Bool) { so %gate<iz4><candidate_present> || %gate<iz4><base_present> }

# ------------------------------------------------------------ a pass, as a commit hears it

#| A pass, as a commit hears it: nothing at all, unless a line would be
#| welcome.  A failing test that holds nobody yet is one line with its fix;
#| a yes that was given is confirmed.  Nothing else is worth an interruption.
sub brief-line(%gate --> Str) is export {
    my $exploring = %gate<vibe> // %gate<settling> // {};
    my @failed    = $exploring<failing> ?? failed-checks(%gate) !! ();
    return @failed.map({
        "✕ {(.<invariants> || ['an invariant']).join(', ')} may be broken: {.<file>} failed. Nothing is held while it is exploring. To fix: make {.<file>} pass."
    }).join("\n") if @failed;

    (%gate<approval><status> // '') eq 'valid'
        ?? "✓ iz4: the change to what this promises is agreed, by {%gate<approval><approved_by>}."
        !! '';
}

# ------------------------------------------------------------ a held commit

#| Why a commit is held, and the rows that show it.
class Reason {
    has Str $.why;
    has     @.rows;
}

#| A held commit, said short: what was protected, in the promise's own
#| words, and the step that puts it right.  'iz4 gate' has the whole table.
sub hold-screen(%gate, $doc --> Screen) is export {
    my $enforced = %gate<mode> eq 'enforce';
    my $reason   = do given %gate<outcome> {
        when 'blocked'            { why-it-is-blocked(%gate, $doc) }
        when 'agreement-required' { why-it-waits-for-a-yes(%gate, :$enforced) }
        default                   { why-nothing-can-be-said(%gate) }
    };
    my $sc = Screen.new(:heading(($enforced ?? 'iz4 kept this commit back: ' !! 'iz4 noticed: ') ~ $reason.why ~ '.'));
    $sc.lines(|$reason.rows) if $reason.rows;
    add-the-steps($sc, %gate<next>, :$enforced);
    $sc.doc = %gate;
    $sc;
}

sub why-it-is-blocked(%gate, $doc --> Reason) {
    my @failed = failed-checks(%gate);
    return Reason.new(:why('the IZ4 itself needs putting right'), :rows(what-changed-in-words(%gate).map({ "  $_" })))
        unless @failed;

    my $domain = ($doc andthen .domain) // '';
    my @ids    = @failed.map({ |.<invariants> }).unique;
    mark-solid(%( @ids.map({ $_ => 'broken' }) ));
    my $width  = @ids.map({ short-name($_, $domain).chars }).max // 0;
    my @rows;
    @rows.append: rows-for-a-failed-test($_, $doc, :$domain, :$width) for @failed;
    Reason.new(:why(@ids == 1 ?? "the test for {short-name(@ids[0], $domain)} failed" !! "the tests for {+@ids} promises failed"), :@rows);
}

#| Each promise a failed test stands for, in its own words, and under it
#| what the test said.
sub rows-for-a-failed-test(%check, $doc, Str :$domain, :$width --> List) {
    my $what-failed = ' ' x ($width + 6) ~ "{%check<file>} failed" ~ (%check<detail> ?? ": {%check<detail>}" !! '');
    (%check<invariants> || ['(no invariant named)']).map(-> $id {
        my $promise = $doc.defined ?? (try $doc.invariant($id)) !! Nil;
        |(sprintf('  %s %-*s  %s', mark-shown($id), $width, short-name($id, $domain), ($promise andthen .text) // ''), $what-failed)
    }).List;
}

sub why-it-waits-for-a-yes(%gate, Bool :$enforced --> Reason) {
    my $why = ($enforced ?? 'it changes ' !! 'this changes ')
        ~ (%gate<changes> ?? 'what the software promises, and that is yours to decide'
                          !! 'a test that protects a promise, and whether it still protects is yours to say');
    my @rows = what-changed-in-words(%gate).map({ "  $_" });
    @rows.push: "  the approval on file does not cover it: {%gate<approval><reasons>.join('; ')}"
        if (%gate<approval><status> // '') eq 'invalid';
    Reason.new(:$why, :@rows);
}

sub why-nothing-can-be-said(%gate --> Reason) {
    my @unrun = %gate<checks>.grep({ .<outcome> eq any(<timeout unassessed>) });
    my @rows  = @unrun.map({ "  ? {.<file>} {.<outcome>}" ~ (.<detail> ?? ": {.<detail>}" !! '') });
    @rows.append: %gate<notes>.map({ "  $_" });
    Reason.new(:why('a check could not run, so nothing can be said to hold'), :@rows);
}

#| One step is one line: the reason in brackets was said above.
sub add-the-steps(Screen $sc, $next, Bool :$enforced) {
    my @steps = $next.map({ .split(/\h ** 3..*/)[0] });
    return unless @steps;
    @steps[0] ~= '   (a person, at a terminal)' if @steps[0] eq 'iz4 approve';
    return $sc.lines(pretty("next:  {@steps[0]}"), |('       then commit again' if $enforced)) if @steps == 1;
    $sc.steps(@steps, |(:then('commit') if $enforced));
}

# ------------------------------------------------------------ a pass, for a person who ran it

#| A pass, as a person who typed 'iz4 gate' needs it: one line that says
#| what changed and what was checked, then each change in its own words.
#| It never says a check passed that did not run.  Nothing (the Screen type
#| itself) when the screen has more to say than one line can hold.
sub gate-pass-screen(%gate, Str :$what = 'the staged change' --> Screen) is export {
    return Screen unless one-line-says-it(%gate);
    my $present  = an-iz4-is-here(%gate);
    my @unstaged = |(%gate<unstaged> // ());
    my $sc = Screen.new(:command<gate>, :context($what));
    $sc.lines(|the-pass-in-a-line(%gate, @unstaged, :$present));
    $sc.next(["git add {@unstaged.join(' ')}   then iz4 gate again"]) if @unstaged;
    $sc.lines(|what-changed-in-words(%gate).map({ "  $_" })) if $present && (%gate<changes> || loud-protections(%gate));
    $sc.lines(|%gate<notes>.map({ pretty("note: $_") })) if %gate<notes>;
    $sc.doc = %gate;
    $sc;
}

#| Whether a pass is plain enough for one line: every check passed, there
#| is nothing a person should look at, and no yes was already given.
sub one-line-says-it(%gate --> Bool) {
    return False unless %gate<outcome> eq 'pass';
    return False if (%gate<checks> // ()).grep({ .<outcome> ne 'passed' });
    return False if %gate<touches> || (%gate<approval><status> // 'missing') ne 'missing' && (%gate<changes> || %gate<protections>);
    return False if !%gate<vibe> && (%gate<changes> || loud-protections(%gate));
    True;
}

#| An IZ4 or a protecting test edited but not staged was not judged: that
#| is said beside the pass, and when nothing at all is staged, that nothing
#| was judged is said in place of a pass.
sub the-pass-in-a-line(%gate, @unstaged, Bool :$present --> List) {
    my $nothing-staged = (%gate<selection> // '') eq 'staged' && (%gate<candidate> // '') eq (%gate<base> // 'none');
    return (pretty("  ? nothing judged: nothing is staged, and {unstaged-words(@unstaged)}"),) if @unstaged && $nothing-staged;
    # no IZ4 in what is staged or in what was committed, and one waits in the working tree
    return (pretty("  ? nothing judged: {unstaged-words(@unstaged)}"),) if @unstaged && !$present;

    my $checked = what-a-pass-checked(%gate, :$present);
    (pretty("  ✓ pass: {what-a-pass-changed(%gate, :$present)}" ~ ($checked ?? "; $checked" !! '')),
     |(@unstaged ?? (pretty("  ? not judged: {unstaged-words(@unstaged)}"),) !! ())).List;
}

sub what-a-pass-changed(%gate, Bool :$present --> Str) {
    return 'nothing is committed to here' unless $present;
    my $changes     = +%gate<changes>;
    my $protections = +loud-protections(%gate);
    return 'no commitment or protection changed' unless $changes || $protections;
    "{counted($changes, 'change')} to what it promises" ~ ($protections ?? ", $protections to a protection" !! '')
        ~ ", still exploring, so nothing waits for a yes";
}

sub what-a-pass-checked(%gate, Bool :$present --> Str) {
    return '' unless $present;
    given +(%gate<checks> // ()) {
        when 0  { 'no test names an invariant, so no check was run' }
        when 1  { 'the 1 protecting test passed' }
        default { "all $_ protecting tests passed" }
    }
}

# ------------------------------------------------------------ the whole screen

#| The gate's answer for a person, on the screen layer: each protected
#| invariant by name with its mark, then the test that showed it; the
#| outcome, what changed, the approval and the mode as a table; the next
#| steps; and, when everything held, a line that says so.
sub gate-screen(%gate, Str :$again, Str :$domain = '', :@order, Str :$what = 'the staged change' --> Screen) is export {
    my $present = an-iz4-is-here(%gate);
    my $sc = Screen.new(:command<gate>, :context($what));
    add-a-row-for-each-invariant($sc, %gate, :$domain, :@order) if $present;
    $sc.rows(the-table(%gate, :$present).map({ .[0] => .[1] }));
    # what each change is, under the table that counts them
    $sc.lines(|what-changed-in-words(%gate).map({ "  $_" }), |quiet-protections(%gate).map({ "  ({.<detail>})" }).unique) if $present;

    my @notes = the-notes(%gate);
    $sc.lines(|@notes.map({ pretty($_) })) if @notes;
    $sc.steps(%gate<next>, :then($again)) if %gate<next>;
    # when every check held and nothing it promises changed, say so plainly, last
    my @checks = |(%gate<checks> // ());
    $sc.note("All held: {+@checks} of {+@checks} protecting test{s-for(+@checks)} passed, and no commitment changed.")
        if %gate<outcome> eq 'pass' && @checks && @checks.all<outcome> eq 'passed' && !%gate<vibe>;
    $sc.doc = %gate;
    $sc;
}

#| One row per invariant, the name first, then the test that showed it, in
#| the order the IZ4 writes them, as status shows them.
sub add-a-row-for-each-invariant(Screen $sc, %gate, Str :$domain, :@order) {
    return $sc.lines('  · no test names an invariant, so no check was run') unless %gate<checks>;

    my %place = @order.antipairs;
    my @rows  = %gate<checks>.map(-> %check { |(%check<invariants> || ['(no invariant named)']).map({ %( id => $_, check => %check ) }) })
                             .sort({ %place{.<id>} // Inf });
    my %state = @rows.map({ .<id> => state-shown-by(.<check>) });
    mark-solid(%state);
    my $width = @rows.map({ short-name(.<id>, $domain).chars }).max;
    $sc.lines(|@rows.map(-> %row {
        my %check = %row<check>;
        sprintf('  %s %-*s  %s', mark-shown(%row<id>), $width, short-name(%row<id>, $domain),
                "{%check<file>} {%check<outcome>}" ~ (%check<detail> ?? ": {%check<detail>}" !! ''))
    }));
    $sc.lines(pretty('  ' ~ marks-legend())) if pretty-on();
}

sub state-shown-by(%check --> Str) {
    given %check<outcome> {
        when 'passed' { 'held' }
        when 'failed' { 'broken' }
        default       { 'unknown' }
    }
}

#| The outcome and why; and, where there is an IZ4, what changed, the
#| approval, what was compared and the mode.
sub the-table(%gate, Bool :$present --> List) {
    my @table;
    @table.push: ['outcome', "{%gate<outcome>}: {why-this-outcome(%gate)}"];
    return @table.List unless $present;

    my $changes     = +%gate<changes>;
    my $protections = +loud-protections(%gate);
    @table.push: ['commitments', $changes || $protections
        ?? "{counted($changes, 'change')} to what it promises, $protections to a protection" !! 'unchanged'];
    with the-approval-in-words(%gate<approval>) { @table.push: ['approval', $_] }
    @table.push: ['touches', "{%gate<touches>.map(*.<id>).join(', ')} (by their own words, for a person to look at, not a finding)"] if %gate<touches>;
    @table.push: ['not judged', unstaged-words(%gate<unstaged>.List)] if %gate<unstaged>;
    my $base = %gate<base> eq 'none' ?? 'no base (initial)' !! "{%gate<base_ref>} {%gate<base>.substr(0, SHORT-ID)}";
    @table.push: ['compared', "{%gate<candidate_ref>} {%gate<candidate>.substr(0, SHORT-ID)} against $base"];
    @table.push: ['mode', %gate<mode> eq 'enforce' ?? "enforce: exit {%gate<exit_code>}" !! 'advisory: refuses nothing; --enforce makes the outcome the exit code'];
    @table.List;
}

sub why-this-outcome(%gate --> Str) {
    # a pass with changes is a pass because what changed is exploring: say that, never 'nothing changed'
    my $something-changed = so (%gate<changes> || loud-protections(%gate));
    return 'what changed is exploring, so nothing waits for a yes, and every check that could run passed'
        if %gate<outcome> eq 'pass' && $something-changed;
    given %gate<outcome> {
        when 'pass'               { 'no commitment or protection changed, and every check that could run passed' }
        when 'agreement-required' { 'this changes what the software promises, so it waits for your yes' }
        when 'blocked'            { 'something here needs putting right first; a yes cannot stand in for it' }
        when 'unassessed'         { 'a check could not be run, so this is not a pass' }
        default                   { '' }
    }
}

#| The approval on file for this change, as the table says it; nothing
#| where its standing is none of these.
sub the-approval-in-words($approval) {
    given $approval<status> {
        when 'valid'   { "valid ({$approval<level>}) by {$approval<approved_by>} at {$approval<approved_at>}"
                         ~ ($approval<reasons> ?? "; {$approval<reasons>.join('; ')}" !! '') }
        when 'invalid' { "invalid - {$approval<reasons>.join('; ')}" }
        when 'missing' { 'none for this candidate tree' }
        default        { Str }
    }
}

sub the-notes(%gate --> List) {
    my @notes = |%gate<notes>.map({ "note: $_" });
    with %gate<vibe> {
        @notes.push: "exploring: every invariant of the project's own may still change freely, so nothing here waits for a yes ({.<changes>} changed, {counted(.<failing>, 'test')} failing). 'iz4 establish NAME' when one is agreed.";
    }
    @notes.List;
}
