# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 agent install' and 'iz4 agent status' say, in their own words.
# The sentences live here, apart from the logic that chooses them:
# lib/IZ4/Command/Agents.rakumod and lib/IZ4/Command/Agents/Wiring.rakumod
# find out what is in place and decide which one is said.  What 321
# reports is said as it came, so these take any value.  A sentence with
# something in it is a sub named for the moment it is said; a sentence that
# never changes is a constant.
unit module IZ4::Command::Agents::Words;

use IZ4::Agents::Launcher;     # the oldest 321 that can drive a harness, and where to get one

# ------------------------------------------------------------ agent install

constant TELL-AGENTS-HERE is export = 'tell agents here about the IZ4';

constant ADVISORY-BY-DEFAULT is export =
    'hooks: installing the advisory set by default, since an agent harness is in use here (--/hooks to skip, --strict to add the gates)';

sub only-encourage(Bool :$hooks-wired --> Str) is export {
    "These integrations only encourage adherence in tools that load them"
        ~ ($hooks-wired ?? '; a hook can prove the packet was delivered and a report written, never that an invariant was honoured.' !! '.');
}

sub where-it-landed($mark, $what, $state --> Str) is export { "  $mark $what: $state" }

sub driver-installed($version, $path --> Str) is export {
    "321 $version installed at $path: the environment driver iz4 uses to wire a harness.";
}

sub driver-updated($from, $version, $path --> Str) is export { "321 updated from $from to $version at $path." }
sub driver-note($note --> Str)                     is export { "321: $note" }

sub earlier-hooks-untouched(@legacy --> Str) is export {
    "hooks: the Claude Code hooks an earlier iz4 wrote ({@legacy.join(', ')}) are untouched and still active; 321 {DRIVER-MIN-VERSION} or later can adopt them (321 iz4 install)";
}

constant HOOKS-ARE-THE-DRIVERS-JOB is export =
    "hooks: none installed. Driving an agent harness is 321's job: with 321 {DRIVER-MIN-VERSION} or later ({LAUNCHER-RELEASES}), run 321 iz4 install";

sub hooks-via($version --> Str) is export { "hooks via 321 $version, for every harness it knows:" }

#| What is said when hooks are asked for and nothing here knows a harness.
sub no-driver-here($launcher-version, @legacy --> List) is export {
    ("hooks: not installed.",
     "  IZ4 defines the invariant checks but does not install agent-environment hooks directly.",
     ($launcher-version.defined
         ?? "  No environment driver is available: the 321 here is $launcher-version, and wiring a harness needs {DRIVER-MIN-VERSION} or later."
         !! "  No environment driver is available."),
     "  Install 321 {DRIVER-MIN-VERSION} or later ({LAUNCHER-RELEASES}), then run: 321 iz4 install",
     "  Any other environment can call iz4 itself: iz4 context, iz4 check action, iz4 check change, iz4 verify (docs/drivers.md).",
     |("  The Claude Code hooks an earlier iz4 wrote here ({@legacy.join(', ')}) are untouched and still active." if @legacy)).List;
}

# ------------------------------------------------------------ agent status

sub can-adopt-now($version --> Str) is export { "321 $version can adopt this wiring: 321 iz4 install" }

sub can-adopt-later($launcher-version --> Str) is export {
    "321 {DRIVER-MIN-VERSION} or later can adopt this wiring; "
        ~ ($launcher-version.defined ?? "the 321 here is $launcher-version" !! 'no 321 is installed')
        ~ ". Nothing needs doing until then.";
}

constant NO-IZ4-FOUND is export = '  IZ4: none found in this directory or its parents';

sub the-iz4-is($name, Bool :$valid, :$errors --> Str) is export {
    "  IZ4: $name - " ~ ($valid ?? 'valid' !! "INVALID ($errors errors - run 'iz4 check')");
}

sub status-failed($driver --> Str) is export { "321 is installed at $driver but '321 iz4 status' failed" }

sub too-old-to-wire($version, Bool :$legacy --> Str) is export {
    "321 $version is installed, but wiring a harness needs {DRIVER-MIN-VERSION} or later"
        ~ ($legacy ?? '' !! ": iz4 finds no hooks of its own here, and wires none itself");
}

sub no-launcher($own-agent, Bool :$legacy --> Str) is export {
    "  321, an agent launcher, is not installed: "
        ~ ($own-agent ?? "agent prompts go to your IZ4_AGENT_CMD ($own-agent)"
                      !! "suggest, review and test drafting need it, or your own IZ4_AGENT_CMD")
        ~ ($legacy ?? '' !! ", and iz4 finds no hooks of its own here (iz4 leaves agent environments to a driver: docs/drivers.md)");
}

sub what-is-wired($version --> List) is export {
    ("321 $version, an agent launcher, is installed: agent runs, suggest, review and test drafting go through it,",
     "and it drives iz4 in every harness it knows and says how strongly it is enforced:");
}
