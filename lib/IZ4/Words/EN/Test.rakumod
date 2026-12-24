# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Test;

# What iz4 says under the key 'test.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'test.no-invariants-yet' =>
        '  No project invariants yet; \'iz4 add\' finds one.',

    'test.a-test-for-each' =>
        'a test for each invariant that has none',

    'test.nothing-waits-on-you' =>
        'nothing waits on you',

    'test.no-invariant-to-test' =>
        'no invariant \'{which}\' in {name}; \'iz4 test list\' shows the names',

    'test.not-its-own' =>
        'no invariant {id} in {name} of its own to test',

    'test.a-draft-is-not-evidence' =>
        '  A draft is not evidence until you have read it, run it, seen that it can fail, and deleted that line.',

    'test.a-scaffold-is-not-evidence' =>
        '  A scaffold is not evidence: \'iz4 check\' counts it only once its placeholder is gone.',

    'test.an-agent-could-draft' =>
        '  On a terminal with an agent (IZ4_AGENT_CMD), \'iz4 test\' drafts the real test for you to approve.',

    'test.nothing-to-write' =>
        '  Nothing to write: every invariant already has a test naming it, or its file exists (\'iz4 test list\').',

    'test.read-it' =>
        'read {file}',

    'test.write-the-assertion-in' =>
        'write the assertion in {file}',

    'test.run-it-see-it-fail' =>
        'run it, see that it can fail, then delete its first line',

    'test.it-fails-on-purpose' =>
        'until then it fails, on purpose',

    'test.no-agent-to-draft-with' =>
        '  No agent to draft with (321, or your own IZ4_AGENT_CMD): writing scaffolds for you to fill in.',

    'test.a-scaffold-instead' =>
        '  a scaffold will be written instead',

    'test.no-draft' =>
        '  no draft: {why}; a scaffold will be written instead',

    'test.the-agent-declined' =>
        '  the agent declined: {why}',

    'test.what-the-states-mean.named-a-reviewed-test' =>
        'named: a reviewed test names it; drafted: an agent\'s draft awaiting review; scaffolded: the born-red placeholder; none: nothing.',

    # Within what-the-states-mean().
    'test.what-the-states-mean.evidence-that-an-invariant' =>
        'Evidence that an invariant holds is a test that would fail if it stopped being true; a name alone is not that.',

    'test.no-scaffold-for' =>
        'no scaffold for language \'{language}\'; --lang takes one of {languages}',

    'test.drafted' =>
        '  Drafted {tests} ({language}) in {took}, each marked for review on its first line:',

    'test.scaffolded' =>
        '  Scaffolded {tests} ({language}), each failing until you write the assertion:',

    'test.already-has-a-test' =>
        '  Nothing to write: {ids} already ha{ending} a test naming it (or its file exists).',

;

sub test-in-english(--> Hash) is export { %in-english }
