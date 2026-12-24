# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Status;

# What iz4 says under the key 'status.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'status.foundation-held' =>
        'held, word for word',

    'status.none-of-your-own' =>
        'none of your own yet',

    'status.never-said-to-be-safe' =>
        'file facts and test results, never that the software is safe',

    'status.foundation-changed' =>
        'CHANGED: {status}; iz4 foundation restore puts it back',

    'status.file-errors' =>
        '{errors} errors; iz4 check lists them',

    'status.no-iz4-on-brief' =>
        'iz4 status: no IZ4 here; \'iz4 init\' starts one',

    'status.no-iz4-here' =>
        'No IZ4 here',

    'status.nothing-says' =>
        'Nothing in this directory or its parents says what the software is for.',

    # How settled a project's promises are, in a word or two.
    'status.how-settled.no-promises-of-its' =>
        'no promises of its own yet',

    # Within how-settled.
    'status.how-settled.of-established' =>
        '{own} of {own-b} established',

    # What one run of a test showed, as the row beside an invariant says it.
    'status.outcome-in-words.passed-alone-failed-beside' =>
        'passed alone, failed beside the others',

    # Within outcome-in-words.
    'status.outcome-in-words.not-run' =>
        'not run ({outcome})',

    # What a change to this invariant requires, where that is worth a word.
    'status.how-it-is-governed' =>
        '; exploring',

    # What stands behind an invariant when none of its tests ran.
    'status.evidence-without-a-run.named-by' =>
        'named by ',

    # Within evidence-without-a-run.
    'status.evidence-without-a-run.not-checked-named-by' =>
        'not checked; named by ',

    # Within evidence-without-a-run.
    'status.evidence-without-a-run.no-test-yet' =>
        'no test yet',

    # Within evidence-without-a-run.
    'status.evidence-without-a-run.a-test-not-yet' =>
        'a {kind} test, not yet real',

    # A failing test is never a reason to send anyone to approve: the promise
    # stands as written until a person changes it.
    'status.make-it-pass' =>
        'make {check} pass   ({check-b} is broken; the promise stands as written)',

    'status.run-them-one-at-a-time' =>
        'git config iz4.jobs 1   ({collided} failed beside the others and passed alone: run them one at a time)',

    'status.unseen-changes' =>
        '{unseen} exploring change{unseen-b} no person has seen yet',

    # The heading row over the invariants: how many, and how many held.
    'status.invariants-summary' =>
        '{own} of your own: {percent}% held ({held})',

    # When every one of them held, it is said plainly, last.
    'status.all-of-them-held.all-held-of-invariants' =>
        'All held: {own} of {own} invariants by their tests',

    # Within all-of-them-held.
    'status.all-of-them-held.just-now' =>
        ' just now',

    # Within all-of-them-held.
    'status.all-of-them-held.at-the-last-run' =>
        ' at the last run',

    # Within all-of-them-held.
    'status.all-of-them-held.and-the-foundation-word' =>
        ', and the foundation word for word.',

    'status.staged-files' =>
        'nothing staged',

    'status.not-staged-row.not-staged' =>
        'not staged',

    # Within not-staged-row.
    'status.not-staged-row.no-part-of-this' =>
        'no part of this change yet: git add {unstaged}',

    # A change to what the software promises, said with the gate's verdict.
    'status.changes-a-commitment' =>
        '{changes} to what it promises, {protections} to a protection: {outcome}',

    # A change that leaves every commitment alone, and what it touches: by
    # name when a few, else how many (iz4 review --offline --staged lists them).
    'status.no-commitment-changed.no-commitment-changed' =>
        'no commitment changed',

    # Within no-commitment-changed.
    'status.no-commitment-changed.touches' =>
        '; touches {touched}',

    # Within no-commitment-changed.
    'status.no-commitment-changed.touches-by-their-words' =>
        '; touches {names} by their words',

    # What is actually enforced at a commit, for each state of the hook.
    # They are Lists, so a screen that pads its rows works on a copy.
    'status.commits-row.the-commit-hook-asks' =>
        'the commit hook asks you before a promise changes',

    # Within commits-row().
    'status.commits-row.reported-not-held' =>
        'reported, not held',

    # Within commits-row().
    'status.commits-row.iz-gate-install-enforce' =>
        'iz4 gate install --enforce makes the hook wait for you',

    # Within commits-row().
    'status.commits-row.not-checked' =>
        'not checked',

    # Within commits-row().
    'status.commits-row.no-commit-hook-runs' =>
        'no commit hook runs the gate here: iz4 gate install --enforce',

    'status.nothing-wired.nothing-wired' =>
        'nothing wired',

    # Within nothing-wired.
    'status.nothing-wired.is-installed-iz-install' =>
        '321 {version} is installed: 321 iz4 install',

    # Within nothing-wired.
    'status.nothing-wired.is-not-installed' =>
        '321 is not installed',

    'status.agents-wired.via' =>
        ', via 321 {version}',

    # Within agents-wired.
    'status.agents-wired.hooks-an-earlier-iz' =>
        ', hooks an earlier iz4 wrote',

    # Within agents-wired.
    'status.agents-wired.iz-agent-status-has' =>
        'iz4 agent status has the detail',

    'status.checked-just-now' =>
        '{tests} just now, {seconds}s',

    'status.checked-earlier' =>
        'nothing has changed since; --recheck runs them again',

    'status.nothing-ran' =>
        'nothing ran',

    # When a result is from: a time nobody can read, then seconds to days.
    'status.earlier' =>
        'earlier',

    'status.seconds-ago' => %( one => '{n} second ago', other => '{n} seconds ago' ),
    'status.minutes-ago' => %( one => '{n} minute ago', other => '{n} minutes ago' ),
    'status.hours-ago'   => %( one => '{n} hour ago',   other => '{n} hours ago' ),
    'status.days-ago'    => %( one => '{n} day ago',    other => '{n} days ago' ),

;

sub status-in-english(--> Hash) is export { %in-english }
