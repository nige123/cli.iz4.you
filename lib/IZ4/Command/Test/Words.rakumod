# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 test' says, in its own words.  The sentences live here, apart
# from the logic that chooses them: lib/IZ4/Command/Test.rakumod writes the
# tests and decides which one is said.  A sentence with something in it is
# a sub named for the moment it is said; a sentence that never changes is a
# constant.
unit module IZ4::Command::Test::Words;

use IZ4::CLI::Talk;

# ------------------------------------------------------------ the evidence each has

constant NO-INVARIANTS-YET is export = "  No project invariants yet; 'iz4 add' finds one.";

constant WHAT-THE-STATES-MEAN is export = (
    "named: a reviewed test names it; drafted: an agent's draft awaiting review; scaffolded: the born-red placeholder; none: nothing.",
    "Evidence that an invariant holds is a test that would fail if it stopped being true; a name alone is not that.",
);

constant A-TEST-FOR-EACH      is export = 'a test for each invariant that has none';
constant NOTHING-WAITS-ON-YOU is export = 'nothing waits on you';

# ------------------------------------------------------------ what to write, and in what

sub no-invariant-to-test(Str $which, Str $name --> Str) is export { "no invariant '$which' in $name; 'iz4 test list' shows the names" }
sub not-its-own(Str $id, Str $name --> Str)              is export { "no invariant $id in $name of its own to test" }

sub no-scaffold-for(Str $language, @languages --> Str) is export {
    "no scaffold for language '$language'; --lang takes one of {@languages.join(', ')}";
}

# ------------------------------------------------------------ what was written

sub drafted(Int $tests, Str $language, Str $took --> Str) is export {
    "  Drafted {counted($tests, 'test')} ($language) in $took, each marked for review on its first line:";
}

constant A-DRAFT-IS-NOT-EVIDENCE is export =
    "  A draft is not evidence until you have read it, run it, seen that it can fail, and deleted that line.";

sub scaffolded(Int $tests, Str $language --> Str) is export {
    "  Scaffolded {counted($tests, 'test')} ($language), each failing until you write the assertion:";
}

constant A-SCAFFOLD-IS-NOT-EVIDENCE is export = "  A scaffold is not evidence: 'iz4 check' counts it only once its placeholder is gone.";
constant AN-AGENT-COULD-DRAFT       is export = "  On a terminal with an agent (IZ4_AGENT_CMD), 'iz4 test' drafts the real test for you to approve.";
constant NOTHING-TO-WRITE           is export = "  Nothing to write: every invariant already has a test naming it, or its file exists ('iz4 test list').";

sub already-has-a-test(@ids --> Str) is export {
    "  Nothing to write: {@ids.join(', ')} already ha{@ids == 1 ?? 's' !! 've'} a test naming it (or its file exists).";
}

sub read-it(Str $file --> Str)               is export { "read $file" }
sub write-the-assertion-in(Str $file --> Str) is export { "write the assertion in $file" }

constant RUN-IT-SEE-IT-FAIL  is export = 'run it, see that it can fail, then delete its first line';
constant IT-FAILS-ON-PURPOSE  is export = 'until then it fails, on purpose';

# ------------------------------------------------------------ drafting with an agent

constant NO-AGENT-TO-DRAFT-WITH is export =
    "  No agent to draft with (321, or your own IZ4_AGENT_CMD): writing scaffolds for you to fill in.";
constant A-SCAFFOLD-INSTEAD     is export = '  a scaffold will be written instead';

sub no-draft($why --> Str)           is export { "  no draft: $why; a scaffold will be written instead" }
sub the-agent-declined($why --> Str) is export { "  the agent declined: $why" }
