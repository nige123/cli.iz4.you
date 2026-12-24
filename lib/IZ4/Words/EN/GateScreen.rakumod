# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::GateScreen;

# What iz4 says under the key 'gate-screen.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    # What the gate looked at, when nobody named another tree.
    'gate-screen.the-staged-change' =>
        'the staged change',

    'gate-screen.fix-and-gate-again' =>
        'fix the cause above, then run iz4 gate again',

    'gate-screen.not-a-pass' =>
        'outcome: error - the check could not complete, so this is not a pass',

    'gate-screen.the-gate-failed' =>
        'gate: error - {why}',

    'gate-screen.the-iz4-needs-putting-right' =>
        'the IZ4 itself needs putting right',

    'gate-screen.nothing-can-be-said' =>
        'a check could not run, so nothing can be said to hold',

    'gate-screen.no-invariant-named' =>
        '(no invariant named)',

    # The one step, and who takes it when only a person can.
    'gate-screen.the-next-step' =>
        'next:  {step}',

    'gate-screen.for-a-person' =>
        '   (a person, at a terminal)',

    'gate-screen.then-commit-again' =>
        '       then commit again',

    'gate-screen.a-note' =>
        'note: {note}',

    'gate-screen.nothing-is-committed-to-here' =>
        'nothing is committed to here',

    'gate-screen.nothing-changed' =>
        'no commitment or protection changed',

    # A failing test while its promises are still exploring: one line, and
    # the fix.  Nothing is held for it.
    'gate-screen.may-be-broken.an-invariant' =>
        'an invariant',

    # Within may-be-broken.
    'gate-screen.may-be-broken.may-be-broken-failed' =>
        '{state-marks} {names} may be broken: {test} failed. Nothing is held while it is exploring. To fix: make {test} pass.',

    # A yes that was given, confirmed as the commit goes through.
    'gate-screen.the-change-is-agreed' =>
        '{done-mark} iz4: the change to what this promises is agreed, by {person}.',

    # The first line of a held commit, or of one the gate only noticed.
    'gate-screen.held-heading.iz-kept-this-commit' =>
        'iz4 kept this commit back: ',

    # Within held-heading.
    'gate-screen.held-heading.iz-noticed' =>
        'iz4 noticed: ',

    # The hook as installed, and what it will do.
    'gate-screen.the-hook-is-installed.pre-commit-hook' =>
        'pre-commit hook: {state} (',

    # Within the-hook-is-installed.
    'gate-screen.the-hook-is-installed.it-asks-you-at' =>
        'it asks you at the terminal when a commit changes what the software promises, and holds a commit made by a script or an agent until you have answered',

    # Within the-hook-is-installed.
    'gate-screen.the-hook-is-installed.advisory-it-tells-you' =>
        'advisory: it tells you what a commit changes and never holds one; --enforce makes it wait for your answer',

    # Why a commit is held when tests failed, by the promises they stand for.
    'gate-screen.the-tests-failed.the-test-for-failed' =>
        'the test for {short-names} failed',

    # Within the-tests-failed.
    'gate-screen.the-tests-failed.the-tests-for-promises' =>
        'the tests for {n} promises failed',

    # Why a commit waits for a person: a promise changed, or only a test
    # that protects one.
    'gate-screen.it-waits-for-a-yes.it-changes' =>
        'it changes ',

    # Within it-waits-for-a-yes.
    'gate-screen.it-waits-for-a-yes.this-changes' =>
        'this changes ',

    # Within it-waits-for-a-yes.
    'gate-screen.it-waits-for-a-yes.what-the-software-promises' =>
        'what the software promises, and that is yours to decide',

    # Within it-waits-for-a-yes.
    'gate-screen.it-waits-for-a-yes.a-test-that-protects' =>
        'a test that protects a promise, and whether it still protects is yours to say',

    'gate-screen.the-approval-does-not-cover-it' =>
        'the approval on file does not cover it: {reasons}',

    'gate-screen.stage-and-gate-again' =>
        'git add {unstaged}   then iz4 gate again',

    'gate-screen.the-pass' =>
        '  {done-mark} pass: {what-changed}',

    'gate-screen.nothing-judged.nothing-judged' =>
        '  {unsure-mark} nothing judged: ',

    # Within nothing-judged.
    'gate-screen.nothing-judged.nothing-is-staged-and' =>
        'nothing is staged, and {unstaged}',

    'gate-screen.not-judged' =>
        '  {unsure-mark} not judged: {unstaged}',

    # What a pass let through: changes to promises that are still exploring.
    'gate-screen.changed-while-exploring.to-what-it-promises' =>
        '{changes} to what it promises',

    # Within changed-while-exploring.
    'gate-screen.changed-while-exploring.to-a-protection' =>
        ', {protections} to a protection',

    # Within changed-while-exploring.
    'gate-screen.changed-while-exploring.still-exploring-so-nothing' =>
        ', still exploring, so nothing waits for a yes',

    # What a pass checked, by how many protecting tests ran.
    'gate-screen.what-a-pass-checked.no-test-names-an' =>
        'no test names an invariant, so no check was run',

    # Within what-a-pass-checked.
    'gate-screen.what-a-pass-checked.the-protecting-test-passed' =>
        'the 1 protecting test passed',

    # Within what-a-pass-checked.
    'gate-screen.what-a-pass-checked.all-protecting-tests-passed' =>
        'all {n} protecting tests passed',

    # Said last, when every check held and nothing it promises changed.
    'gate-screen.all-held' =>
        'All held: {checks} of {checks} protecting test{checks-b} passed, and no commitment changed.',

    'gate-screen.no-test-names-an-invariant' =>
        '  {unchanged-mark} no test names an invariant, so no check was run',

    # Why the outcome is what it is, in a clause.
    'gate-screen.why-this-outcome.what-changed-is-exploring' =>
        'what changed is exploring, so nothing waits for a yes, and every check that could run passed',

    # Within why-this-outcome.
    'gate-screen.why-this-outcome.no-commitment-or-protection' =>
        'no commitment or protection changed, and every check that could run passed',

    # Within why-this-outcome.
    'gate-screen.why-this-outcome.this-changes-what-the' =>
        'this changes what the software promises, so it waits for your yes',

    # Within why-this-outcome.
    'gate-screen.why-this-outcome.something-here-needs-putting' =>
        'something here needs putting right first; a yes cannot stand in for it',

    # Within why-this-outcome.
    'gate-screen.why-this-outcome.a-check-could-not' =>
        'a check could not be run, so this is not a pass',

    # The approval on file for this change, as the table says it; nothing
    # where its standing is none of these.
    'gate-screen.the-approval-in-words.valid-by-at' =>
        'valid ({approval}) by {approval-approved-by} at {approval-approved-at}',

    # Within the-approval-in-words.
    'gate-screen.the-approval-in-words.invalid' =>
        'invalid - {approval}',

    # Within the-approval-in-words.
    'gate-screen.the-approval-in-words.none-for-this-candidate' =>
        'none for this candidate tree',

    'gate-screen.commitments-row' =>
        '{changes} to what it promises, {protections} to a protection',

    'gate-screen.touches-row' =>
        '{ids} (by their own words, for a person to look at, not a finding)',

    'gate-screen.not-judged-row' =>
        'not judged',

    'gate-screen.compared-row' =>
        'no base (initial)',

    'gate-screen.mode-row.enforce-exit' =>
        'enforce: exit {exit-code}',

    # Within mode-row.
    'gate-screen.mode-row.advisory-refuses-nothing-enforce' =>
        'advisory: refuses nothing; --enforce makes the outcome the exit code',

    # While every promise is exploring, nothing waits for a yes: said once,
    # with the count of what changed and what is failing.
    'gate-screen.exploring-note' =>
        'exploring: every invariant of the project\'s own may still change freely, so nothing here waits for a yes ({vibe} changed, {vibe-b} failing). \'iz4 establish NAME\' when one is agreed.',

    # A tree someone named, by its id.
    'gate-screen.candidate' =>
        'candidate {candidate}',

;

sub gate-screen-in-english(--> Hash) is export { %in-english }
