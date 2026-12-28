# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the gate says to a person: a pass in a line, a held commit said
# short, and the whole table for whoever asks for it.
unit module IZ4::Command::Gate::Screens;

use IZ4::Settings;
use IZ4::Gate;
use IZ4::CLI::Help;
use IZ4::CLI::Screen;
use IZ4::CLI::Talk;
use IZ4::CLI::Naming;
use IZ4::Command::Gate::Words;
use IZ4::Words;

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
    return @failed.map({ may-be-broken(.<invariants> // (), .<file>) }).join("\n") if @failed;

    (%gate<approval><status> // '') eq 'valid'
        ?? the-change-is-agreed(%gate<approval><approved_by>)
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
    my $sc = Screen.new(:heading(held-heading($reason.why, :$enforced)));
    $sc.lines(|$reason.rows) if $reason.rows;
    add-the-steps($sc, %gate<next>, :$enforced);
    $sc.doc = %gate;
    $sc;
}

sub why-it-is-blocked(%gate, $doc --> Reason) {
    my @failed = failed-checks(%gate);
    return Reason.new(:why(phrase('gate-screen.the-iz4-needs-putting-right')), :rows(what-changed-in-words(%gate).map({ "  $_" })))
        unless @failed;

    my $domain = ($doc andthen .domain) // '';
    my @ids    = @failed.map({ |.<invariants> }).unique;
    mark-solid(%( @ids.map({ $_ => 'broken' }) ));
    my $width  = @ids.map({ short-name($_, $domain).chars }).max // 0;
    my @rows;
    @rows.append: rows-for-a-failed-test($_, $doc, :$domain, :$width) for @failed;
    Reason.new(:why(the-tests-failed(@ids.map({ short-name($_, $domain) }))), :@rows);
}

#| Each promise a failed test stands for, in its own words, and under it
#| what the test said.
sub rows-for-a-failed-test(%check, $doc, Str :$domain, :$width --> List) {
    my $what-failed = ' ' x ($width + 6) ~ the-check-says(%check);
    (%check<invariants> || [phrase('gate-screen.no-invariant-named')]).map(-> $id {
        my $promise = $doc.defined ?? (try $doc.invariant($id)) !! Nil;
        |(sprintf('  %s %-*s  %s', mark-shown($id), $width, short-name($id, $domain), ($promise andthen .always) // ''), $what-failed)
    }).List;
}

sub why-it-waits-for-a-yes(%gate, Bool :$enforced --> Reason) {
    my $why  = it-waits-for-a-yes(:$enforced, :a-promise-changed(so %gate<changes>));
    my @rows = what-changed-in-words(%gate).map({ "  $_" });
    @rows.push: "  " ~ the-approval-does-not-cover-it(%gate<approval><reasons>)
        if (%gate<approval><status> // '') eq 'invalid';
    Reason.new(:$why, :@rows);
}

sub why-nothing-can-be-said(%gate --> Reason) {
    my @unrun = %gate<checks>.grep({ .<outcome> eq any(<timeout unassessed>) });
    my @rows  = @unrun.map({ "  " ~ the-check-could-not-run($_) });
    @rows.append: %gate<notes>.map({ "  $_" });
    Reason.new(:why(phrase('gate-screen.nothing-can-be-said')), :@rows);
}

#| One step is one line: the reason in brackets was said above.
sub add-the-steps(Screen $sc, $next, Bool :$enforced) {
    my @steps = $next.map({ .split(/\h ** 3..*/)[0] });
    return unless @steps;
    @steps[0] ~= phrase('gate-screen.for-a-person') if @steps[0] eq 'iz4 approve';
    return $sc.lines(pretty(phrase('gate-screen.the-next-step', step => @steps[0])), |(phrase('gate-screen.then-commit-again') if $enforced)) if @steps == 1;
    $sc.steps(@steps, |(:then('commit') if $enforced));
}

# ------------------------------------------------------------ a pass, for a person who ran it

#| A pass, as a person who typed 'iz4 gate' needs it: one line that says
#| what changed and what was checked, then each change in its own words.
#| It never says a check passed that did not run.  Nothing (the Screen type
#| itself) when the screen has more to say than one line can hold.
sub gate-pass-screen(%gate, Str :$what = phrase('gate-screen.the-staged-change') --> Screen) is export {
    return Screen unless one-line-says-it(%gate);
    my $present  = an-iz4-is-here(%gate);
    my @unstaged = |(%gate<unstaged> // ());
    my $sc = Screen.new(:command<gate>, :context($what));
    $sc.lines(|the-pass-in-a-line(%gate, @unstaged, :$present));
    $sc.next([stage-and-gate-again(@unstaged)]) if @unstaged;
    $sc.lines(|what-changed-in-words(%gate).map({ "  $_" })) if $present and something-loud-changed(%gate);
    $sc.lines(|%gate<notes>.map({ pretty(phrase('gate-screen.a-note', note => $_)) })) if %gate<notes>;
    $sc.doc = %gate;
    $sc;
}

#| Whether a pass is plain enough for one line: every check passed, there
#| is nothing a person should look at, and no yes was already given.
sub one-line-says-it(%gate --> Bool) {
    return False unless %gate<outcome> eq 'pass';
    return False if (%gate<checks> // ()).grep({ .<outcome> ne 'passed' });
    return False if %gate<touches>;
    return False if a-yes-was-given(%gate) and something-changed(%gate);
    return False if not %gate<vibe> and something-loud-changed(%gate);
    True;
}

sub a-yes-was-given(%gate --> Bool) { (%gate<approval><status> // 'missing') ne 'missing' }

#| Whether the change touches a promise, or anything that protects one.
sub something-changed(%gate --> Bool) {
    return True if %gate<changes>;
    ?%gate<protections>;
}

#| Whether the change touches a promise, or protects one in a way a person
#| should hear about.
sub something-loud-changed(%gate --> Bool) {
    return True if %gate<changes>;
    ?loud-protections(%gate);
}

#| Whether everything held: the gate passed, every check passed, and the
#| file is not exploring.
sub everything-held(%gate, @checks --> Bool) {
    return False unless %gate<outcome> eq 'pass';
    return False unless @checks;
    return False if %gate<vibe>;
    ?(@checks.all<outcome> eq 'passed');
}

#| An IZ4 or a protecting test edited but not staged was not judged: that
#| is said beside the pass, and when nothing at all is staged, that nothing
#| was judged is said in place of a pass.
sub the-pass-in-a-line(%gate, @unstaged, Bool :$present --> List) {
    my $nothing-staged = (%gate<selection> // '') eq 'staged' && (%gate<candidate> // '') eq (%gate<base> // 'none');
    return (pretty(nothing-judged(unstaged-words(@unstaged), :nothing-staged)),) if @unstaged and $nothing-staged;
    # no IZ4 in what is staged or in what was committed, and one waits in the working tree
    return (pretty(nothing-judged(unstaged-words(@unstaged))),) if @unstaged and not $present;

    my $checked = $present ?? what-a-pass-checked(+(%gate<checks> // ())) !! '';
    (pretty(the-pass(what-a-pass-changed(%gate, :$present), $checked)),
     |(@unstaged ?? (pretty(not-judged(unstaged-words(@unstaged))),) !! ())).List;
}

sub what-a-pass-changed(%gate, Bool :$present --> Str) {
    return phrase('gate-screen.nothing-is-committed-to-here') unless $present;
    my $changes     = +%gate<changes>;
    my $protections = +loud-protections(%gate);
    return phrase('gate-screen.nothing-changed') if not $changes and not $protections;
    changed-while-exploring($changes, $protections);
}

# ------------------------------------------------------------ the whole screen

#| The gate's answer for a person, on the screen layer: each protected
#| invariant by name with its mark, then the test that showed it; the
#| outcome, what changed, the approval and the mode as a table; the next
#| steps; and, when everything held, a line that says so.
sub gate-screen(%gate, Str :$again, Str :$domain = '', :@order, Str :$what = phrase('gate-screen.the-staged-change') --> Screen) is export {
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
    $sc.note(all-held(+@checks)) if everything-held(%gate, @checks);
    $sc.doc = %gate;
    $sc;
}

#| One row per invariant, the name first, then the test that showed it, in
#| the order the IZ4 writes them, as status shows them.
sub add-a-row-for-each-invariant(Screen $sc, %gate, Str :$domain, :@order) {
    return $sc.lines(no-test-names-an-invariant()) unless %gate<checks>;

    my %place = @order.antipairs;
    my @rows  = %gate<checks>.map(-> %check { |(%check<invariants> || [phrase('gate-screen.no-invariant-named')]).map({ %( id => $_, check => %check ) }) })
                             .sort({ %place{.<id>} // Inf });
    my %state = @rows.map({ .<id> => state-shown-by(.<check>) });
    mark-solid(%state);
    my $width = @rows.map({ short-name(.<id>, $domain).chars }).max;
    $sc.lines(|@rows.map(-> %row {
        my %check = %row<check>;
        sprintf('  %s %-*s  %s', mark-shown(%row<id>), $width, short-name(%row<id>, $domain), the-check-says(%check))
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
    my $something-changed = so (%gate<changes> || loud-protections(%gate));
    my @table = outcome-row(%gate<outcome>, why-this-outcome(%gate<outcome>, :$something-changed)),;
    return @table.List unless $present;

    @table.push: commitments-row(+%gate<changes>, +loud-protections(%gate));
    with the-approval-in-words(%gate<approval>) { @table.push: approval-row($_) }
    @table.push: touches-row(%gate<touches>.map(*.<id>)) if %gate<touches>;
    @table.push: not-judged-row(unstaged-words(%gate<unstaged>.List)) if %gate<unstaged>;
    @table.push: compared-row(the-tree(%gate<candidate_ref>, %gate<candidate>), the-base(%gate));
    @table.push: mode-row(:enforced(%gate<mode> eq 'enforce'), :exit-code(%gate<exit_code>));
    @table.List;
}

#| A tree as the table names it: where it came from and its short id.
sub the-tree(Str $ref, Str $id --> Str) { "$ref {$id.substr(0, SHORT-ID)}" }

sub the-base(%gate --> Str) { %gate<base> eq 'none' ?? '' !! the-tree(%gate<base_ref>, %gate<base>) }

sub the-notes(%gate --> List) {
    my @notes = |%gate<notes>.map({ phrase('gate-screen.a-note', note => $_) });
    @notes.push: exploring-note($_) with %gate<vibe>;
    @notes.List;
}
