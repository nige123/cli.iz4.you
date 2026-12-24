# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing the gate's sentences: which sentence is said, and what goes in
# it.  The sentences themselves are in
# lib/IZ4/Words/EN/GateScreen.rakumod, each under a key that begins
# 'gate-screen.', so they can be read, rewritten and translated as
# writing.
unit module IZ4::Command::Gate::Words;

use IZ4::Settings;
use IZ4::CLI::Talk;
use IZ4::Words;

# ------------------------------------------------------------ a commit, as the hook says it

#| A failing test while its promises are still exploring: one line, and
#| the fix.  Nothing is held for it.
sub may-be-broken(@promises, Str $test --> Str) is export {
    my $names = (@promises || [phrase('gate-screen.may-be-broken.an-invariant')]).join(', ');
    phrase('gate-screen.may-be-broken.may-be-broken-failed', state-marks => STATE-MARKS<broken>[0], names => $names, test => $test);
}

#| A yes that was given, confirmed as the commit goes through.
sub the-change-is-agreed(Str $person --> Str) is export {
    phrase('gate-screen.the-change-is-agreed', done-mark => DONE-MARK, person => $person);
}

#| The first line of a held commit, or of one the gate only noticed.
sub held-heading(Str $why, Bool :$enforced --> Str) is export {
    ($enforced ?? phrase('gate-screen.held-heading.iz-kept-this-commit') !! phrase('gate-screen.held-heading.iz-noticed')) ~ $why ~ '.';
}

# ------------------------------------------------------------ the title

#| What the gate looked at: a tree someone named, or the staged change.
sub what-was-judged($candidate --> Str) is export {
    $candidate.defined ?? phrase('gate-screen.candidate', :$candidate) !! phrase('gate-screen.the-staged-change');
}

# ------------------------------------------------------------ the hook, installed

#| The hook as installed, and what it will do.
sub the-hook-is-installed(Str $state, Bool :$enforced --> Str) is export {
    phrase('gate-screen.the-hook-is-installed.pre-commit-hook', state => $state) ~ ($enforced
        ?? phrase('gate-screen.the-hook-is-installed.it-asks-you-at')
        !! phrase('gate-screen.the-hook-is-installed.advisory-it-tells-you')) ~ ')';
}

# ------------------------------------------------------------ why a commit is held

#| Why a commit is held when tests failed, by the promises they stand for.
sub the-tests-failed(@short-names --> Str) is export {
    @short-names == 1
        ?? phrase('gate-screen.the-tests-failed.the-test-for-failed', short-names => @short-names[0])
        !! phrase('gate-screen.the-tests-failed.the-tests-for-promises', n => +@short-names);
}

#| Why a commit waits for a person: a promise changed, or only a test
#| that protects one.
sub it-waits-for-a-yes(Bool :$enforced, Bool :$a-promise-changed --> Str) is export {
    ($enforced ?? phrase('gate-screen.it-waits-for-a-yes.it-changes') !! phrase('gate-screen.it-waits-for-a-yes.this-changes'))
        ~ ($a-promise-changed
            ?? phrase('gate-screen.it-waits-for-a-yes.what-the-software-promises')
            !! phrase('gate-screen.it-waits-for-a-yes.a-test-that-protects'));
}

sub the-approval-does-not-cover-it(@reasons --> Str) is export {
    phrase('gate-screen.the-approval-does-not-cover-it', reasons => @reasons.join('; '));
}

#| What a check said: its file and outcome, and what it reported.
sub the-check-says(%check --> Str) is export {
    "{%check<file>} {%check<outcome>}" ~ (%check<detail> ?? ": {%check<detail>}" !! '');
}

sub the-check-could-not-run(%check --> Str) is export {
    "{UNSURE-MARK} {the-check-says(%check)}";
}

# ------------------------------------------------------------ the steps

sub stage-and-gate-again(@unstaged --> Str) is export {
    phrase('gate-screen.stage-and-gate-again', unstaged => @unstaged.join(' '));
}

# ------------------------------------------------------------ a pass

sub the-pass(Str $what-changed, Str $what-was-checked --> Str) is export {
    phrase('gate-screen.the-pass', done-mark => DONE-MARK, what-changed => $what-changed) ~ ($what-was-checked ?? "; $what-was-checked" !! '');
}

sub nothing-judged(Str $unstaged, Bool :$nothing-staged --> Str) is export {
    phrase('gate-screen.nothing-judged.nothing-judged', unsure-mark => UNSURE-MARK) ~ ($nothing-staged ?? phrase('gate-screen.nothing-judged.nothing-is-staged-and', unstaged => $unstaged) !! $unstaged);
}

sub not-judged(Str $unstaged --> Str) is export { phrase('gate-screen.not-judged', unsure-mark => UNSURE-MARK, unstaged => $unstaged) }

#| What a pass let through: changes to promises that are still exploring.
sub changed-while-exploring(Int $changes, Int $protections --> Str) is export {
    phrase('gate-screen.changed-while-exploring.to-what-it-promises', changes => counted($changes, 'change')) ~ ($protections ?? phrase('gate-screen.changed-while-exploring.to-a-protection', protections => $protections) !! '')
        ~ phrase('gate-screen.changed-while-exploring.still-exploring-so-nothing');
}

#| What a pass checked, by how many protecting tests ran.
sub what-a-pass-checked(Int $checks --> Str) is export {
    given $checks {
        when 0  { phrase('gate-screen.what-a-pass-checked.no-test-names-an') }
        when 1  { phrase('gate-screen.what-a-pass-checked.the-protecting-test-passed') }
        default { phrase('gate-screen.what-a-pass-checked.all-protecting-tests-passed', n => $_) }
    }
}

#| Said last, when every check held and nothing it promises changed.
sub all-held(Int $checks --> Str) is export {
    phrase('gate-screen.all-held', checks => $checks, checks-b => s-for($checks));
}

# ------------------------------------------------------------ the whole screen

sub no-test-names-an-invariant() is export { phrase('gate-screen.no-test-names-an-invariant', unchanged-mark => UNCHANGED-MARK) }

#| Why the outcome is what it is, in a clause.
sub why-this-outcome(Str $outcome, Bool :$something-changed --> Str) is export {
    # a pass with changes is a pass because what changed is exploring: say that, never 'nothing changed'
    return phrase('gate-screen.why-this-outcome.what-changed-is-exploring')
        if $outcome eq 'pass' and $something-changed;
    given $outcome {
        when 'pass'               { phrase('gate-screen.why-this-outcome.no-commitment-or-protection') }
        when 'agreement-required' { phrase('gate-screen.why-this-outcome.this-changes-what-the') }
        when 'blocked'            { phrase('gate-screen.why-this-outcome.something-here-needs-putting') }
        when 'unassessed'         { phrase('gate-screen.why-this-outcome.a-check-could-not') }
        default                   { '' }
    }
}

#| The approval on file for this change, as the table says it; nothing
#| where its standing is none of these.
sub the-approval-in-words($approval) is export {
    given $approval<status> {
        when 'valid'   { phrase('gate-screen.the-approval-in-words.valid-by-at', approval => $approval<level>, approval-approved-by => $approval<approved_by>, approval-approved-at => $approval<approved_at>)
                         ~ ($approval<reasons> ?? "; {$approval<reasons>.join('; ')}" !! '') }
        when 'invalid' { phrase('gate-screen.the-approval-in-words.invalid', approval => $approval<reasons>.join('; ')) }
        when 'missing' { phrase('gate-screen.the-approval-in-words.none-for-this-candidate') }
        default        { Str }
    }
}

# The rows of the table, label first.
sub outcome-row(Str $outcome, Str $why --> List) is export { ('outcome', "$outcome: $why") }

sub commitments-row(Int $changes, Int $protections --> List) is export {
    ('commitments', $changes || $protections
        ?? phrase('gate-screen.commitments-row', changes => counted($changes, 'change'), protections => $protections)
        !! 'unchanged');
}

sub approval-row(Str $approval --> List) is export { ('approval', $approval) }

sub touches-row(@ids --> List) is export {
    ('touches', phrase('gate-screen.touches-row', ids => @ids.join(', ')));
}

sub not-judged-row(Str $unstaged --> List) is export { (phrase('gate-screen.not-judged-row'), $unstaged) }

sub compared-row(Str $candidate, Str $base --> List) is export {
    ('compared', "$candidate against " ~ ($base || phrase('gate-screen.compared-row')));
}

sub mode-row(Bool :$enforced, :$exit-code --> List) is export {
    ('mode', $enforced
        ?? phrase('gate-screen.mode-row.enforce-exit', exit-code => $exit-code)
        !! phrase('gate-screen.mode-row.advisory-refuses-nothing-enforce'));
}

#| While every promise is exploring, nothing waits for a yes: said once,
#| with the count of what changed and what is failing.
sub exploring-note(%vibe --> Str) is export {
    phrase('gate-screen.exploring-note', vibe => %vibe<changes>, vibe-b => counted(%vibe<failing>, 'test'));
}
