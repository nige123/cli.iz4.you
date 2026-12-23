# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the gate says, in its own words.  The sentences live here, apart
# from the logic that chooses them, so they can be read and rewritten as
# writing: lib/IZ4/Command/Gate/Screens.rakumod decides which one is said,
# and when.  A sentence with something in it is a sub named for the moment
# it is said; a sentence that never changes is a constant.
unit module IZ4::Command::Gate::Words;

use IZ4::Settings;
use IZ4::CLI::Talk;

# ------------------------------------------------------------ a commit, as the hook says it

#| A failing test while its promises are still exploring: one line, and
#| the fix.  Nothing is held for it.
sub may-be-broken(@promises, Str $test --> Str) is export {
    my $names = (@promises || ['an invariant']).join(', ');
    "{STATE-MARKS<broken>[0]} $names may be broken: $test failed. Nothing is held while it is exploring. To fix: make $test pass.";
}

#| A yes that was given, confirmed as the commit goes through.
sub the-change-is-agreed(Str $person --> Str) is export {
    "{DONE-MARK} iz4: the change to what this promises is agreed, by $person.";
}

#| The first line of a held commit, or of one the gate only noticed.
sub held-heading(Str $why, Bool :$enforced --> Str) is export {
    ($enforced ?? 'iz4 kept this commit back: ' !! 'iz4 noticed: ') ~ $why ~ '.';
}

# ------------------------------------------------------------ the title

#| What the gate looked at, when nobody named another tree.
constant THE-STAGED-CHANGE is export = 'the staged change';

#| What the gate looked at: a tree someone named, or the staged change.
sub what-was-judged($candidate --> Str) is export {
    $candidate.defined ?? "candidate $candidate" !! THE-STAGED-CHANGE;
}

# ------------------------------------------------------------ the hook, installed

#| The hook as installed, and what it will do.
sub the-hook-is-installed(Str $state, Bool :$enforced --> Str) is export {
    "pre-commit hook: $state (" ~ ($enforced
        ?? 'it asks you at the terminal when a commit changes what the software promises, and holds a commit made by a script or an agent until you have answered'
        !! 'advisory: it tells you what a commit changes and never holds one; --enforce makes it wait for your answer') ~ ')';
}

# ------------------------------------------------------------ a gate that could not run

constant FIX-AND-GATE-AGAIN is export = 'fix the cause above, then run iz4 gate again';
constant NOT-A-PASS         is export = 'outcome: error - the check could not complete, so this is not a pass';

sub the-gate-failed(Str $why --> Str) is export { "gate: error - $why" }

# ------------------------------------------------------------ why a commit is held

constant THE-IZ4-NEEDS-PUTTING-RIGHT is export = 'the IZ4 itself needs putting right';
constant NOTHING-CAN-BE-SAID         is export = 'a check could not run, so nothing can be said to hold';
constant NO-INVARIANT-NAMED          is export = '(no invariant named)';

#| Why a commit is held when tests failed, by the promises they stand for.
sub the-tests-failed(@short-names --> Str) is export {
    @short-names == 1
        ?? "the test for {@short-names[0]} failed"
        !! "the tests for {+@short-names} promises failed";
}

#| Why a commit waits for a person: a promise changed, or only a test
#| that protects one.
sub it-waits-for-a-yes(Bool :$enforced, Bool :$a-promise-changed --> Str) is export {
    ($enforced ?? 'it changes ' !! 'this changes ')
        ~ ($a-promise-changed
            ?? 'what the software promises, and that is yours to decide'
            !! 'a test that protects a promise, and whether it still protects is yours to say');
}

sub the-approval-does-not-cover-it(@reasons --> Str) is export {
    "the approval on file does not cover it: {@reasons.join('; ')}";
}

#| What a check said: its file and outcome, and what it reported.
sub the-check-says(%check --> Str) is export {
    "{%check<file>} {%check<outcome>}" ~ (%check<detail> ?? ": {%check<detail>}" !! '');
}

sub the-check-could-not-run(%check --> Str) is export {
    "{UNSURE-MARK} {the-check-says(%check)}";
}

# ------------------------------------------------------------ the steps

#| The one step, and who takes it when only a person can.
sub the-next-step(Str $step --> Str) is export { "next:  $step" }

constant FOR-A-PERSON      is export = '   (a person, at a terminal)';
constant THEN-COMMIT-AGAIN is export = '       then commit again';

sub stage-and-gate-again(@unstaged --> Str) is export {
    "git add {@unstaged.join(' ')}   then iz4 gate again";
}

sub a-note(Str $note --> Str) is export { "note: $note" }

# ------------------------------------------------------------ a pass

sub the-pass(Str $what-changed, Str $what-was-checked --> Str) is export {
    "  {DONE-MARK} pass: $what-changed" ~ ($what-was-checked ?? "; $what-was-checked" !! '');
}

sub nothing-judged(Str $unstaged, Bool :$nothing-staged --> Str) is export {
    "  {UNSURE-MARK} nothing judged: " ~ ($nothing-staged ?? "nothing is staged, and $unstaged" !! $unstaged);
}

sub not-judged(Str $unstaged --> Str) is export { "  {UNSURE-MARK} not judged: $unstaged" }

constant NOTHING-IS-COMMITTED-TO-HERE is export = 'nothing is committed to here';
constant NOTHING-CHANGED              is export = 'no commitment or protection changed';

#| What a pass let through: changes to promises that are still exploring.
sub changed-while-exploring(Int $changes, Int $protections --> Str) is export {
    "{counted($changes, 'change')} to what it promises" ~ ($protections ?? ", $protections to a protection" !! '')
        ~ ", still exploring, so nothing waits for a yes";
}

#| What a pass checked, by how many protecting tests ran.
sub what-a-pass-checked(Int $checks --> Str) is export {
    given $checks {
        when 0  { 'no test names an invariant, so no check was run' }
        when 1  { 'the 1 protecting test passed' }
        default { "all $_ protecting tests passed" }
    }
}

#| Said last, when every check held and nothing it promises changed.
sub all-held(Int $checks --> Str) is export {
    "All held: $checks of $checks protecting test{s-for($checks)} passed, and no commitment changed.";
}

# ------------------------------------------------------------ the whole screen

constant NO-TEST-NAMES-AN-INVARIANT is export = "  {UNCHANGED-MARK} no test names an invariant, so no check was run";

#| Why the outcome is what it is, in a clause.
sub why-this-outcome(Str $outcome, Bool :$something-changed --> Str) is export {
    # a pass with changes is a pass because what changed is exploring: say that, never 'nothing changed'
    return 'what changed is exploring, so nothing waits for a yes, and every check that could run passed'
        if $outcome eq 'pass' and $something-changed;
    given $outcome {
        when 'pass'               { 'no commitment or protection changed, and every check that could run passed' }
        when 'agreement-required' { 'this changes what the software promises, so it waits for your yes' }
        when 'blocked'            { 'something here needs putting right first; a yes cannot stand in for it' }
        when 'unassessed'         { 'a check could not be run, so this is not a pass' }
        default                   { '' }
    }
}

#| The approval on file for this change, as the table says it; nothing
#| where its standing is none of these.
sub the-approval-in-words($approval) is export {
    given $approval<status> {
        when 'valid'   { "valid ({$approval<level>}) by {$approval<approved_by>} at {$approval<approved_at>}"
                         ~ ($approval<reasons> ?? "; {$approval<reasons>.join('; ')}" !! '') }
        when 'invalid' { "invalid - {$approval<reasons>.join('; ')}" }
        when 'missing' { 'none for this candidate tree' }
        default        { Str }
    }
}

# The rows of the table, label first.
sub outcome-row(Str $outcome, Str $why --> List) is export { ('outcome', "$outcome: $why") }

sub commitments-row(Int $changes, Int $protections --> List) is export {
    ('commitments', $changes || $protections
        ?? "{counted($changes, 'change')} to what it promises, $protections to a protection"
        !! 'unchanged');
}

sub approval-row(Str $approval --> List) is export { ('approval', $approval) }

sub touches-row(@ids --> List) is export {
    ('touches', "{@ids.join(', ')} (by their own words, for a person to look at, not a finding)");
}

sub not-judged-row(Str $unstaged --> List) is export { ('not judged', $unstaged) }

sub compared-row(Str $candidate, Str $base --> List) is export {
    ('compared', "$candidate against " ~ ($base || 'no base (initial)'));
}

sub mode-row(Bool :$enforced, :$exit-code --> List) is export {
    ('mode', $enforced
        ?? "enforce: exit $exit-code"
        !! 'advisory: refuses nothing; --enforce makes the outcome the exit code');
}

#| While every promise is exploring, nothing waits for a yes: said once,
#| with the count of what changed and what is failing.
sub exploring-note(%vibe --> Str) is export {
    "exploring: every invariant of the project's own may still change freely, so nothing here waits for a yes "
        ~ "({%vibe<changes>} changed, {counted(%vibe<failing>, 'test')} failing). 'iz4 establish NAME' when one is agreed.";
}
