# Copyright Nige Ltd. Author: Nigel Hamilton.
# What iz4's agent conveniences say, in their own words: reaching an agent
# through 321, installing 321, and the instruction files iz4 keeps a
# section in.  The sentences live here, apart from the logic that chooses
# them: lib/IZ4/Agents/Launcher.rakumod and
# lib/IZ4/Agents/Integrations.rakumod.  This module is a convenience, as
# they are, and uses nothing of iz4's own.
unit module IZ4::Agents::Words;

# ------------------------------------------------------------ asking an agent through 321

sub no-prompt-package($said --> Str)            is export { "321 could not write its prompt package: $said" }
constant NO-RECEIPT  is export = '321 gave no receipt';
sub the-agent-stopped-to-ask($question --> Str) is export { "the agent stopped to ask: $question" }
constant NO-QUESTION is export = '(no question)';
sub the-run-was-refused($reason --> Str)        is export { "321 refused the run: $reason" }
constant NO-REASON   is export = 'no reason';
sub the-agent-run-ended($status --> Str)        is export { "the agent run $status: " }

#| What to say when nothing here can reach an agent.
sub no-agent-runner($releases --> Str) is export {
    "no agent runner: iz4 runs no agent harness itself. Install 321, an agent launcher ($releases), "
    ~ "or set IZ4_AGENT_CMD to a command of your own that reads the prompt on standard input and prints the reply";
}

# ------------------------------------------------------------ installing 321

sub already-installed($path --> Str)               is export { "321 is already installed at $path, not by iz4; left as is" }
sub not-our-launcher($path --> Str)                is export { "a file named 321 is at $path and iz4 did not put it there; left as is" }
sub none-published-for($kernel, $hardware --> Str) is export { "no published 321 for $kernel on $hardware" }
sub no-latest-release($releases --> Str)           is export { "could not find the latest 321 release at $releases" }
sub the-checksum-did-not-match($asset --> Str)     is export { "checksum mismatch for $asset; nothing was installed" }
constant DOES-NOT-RUN-HERE      is export = 'the published 321 does not run on this system';
constant NOWHERE-TO-INSTALL     is export = 'there is nowhere to install it (no HOME, no iz4 on PATH, no IZ4_BIN)';
constant COULD-NOT-BE-INSTALLED is export = 'the published 321 could not be installed';
constant UNKNOWN-VERSION        is export = '(unknown version)';

sub the-newest-is-too-old($version, $needed --> Str) is export {
    "321 $version is the newest published, and driving an agent harness needs $needed or later";
}

sub the-one-here-is-too-old($version, $needed --> Str) is export {
    "; it is $version, and driving an agent harness needs $needed or later";
}

# ------------------------------------------------------------ the instruction files

sub a-symlink-outside($name, $real --> Str) is export { "$name is a symlink resolving outside the repository ($real); refusing to write" }

sub malformed-markers($name, $tag, $starts, $ends --> Str) is export {
    "$name: malformed $tag markers ($starts start, $ends end); fix the file by hand - nothing was changed";
}

constant FILE-STATE-ONLY is export = 'this reports file state only - never that an agent read the IZ4, followed it, or that the software conforms';

constant INSTALL-CLAUDE is export = "run 'iz4 agent install claude'";
constant INSTALL-SKILL  is export = "run 'iz4 agent install skill'";
constant INSTALL        is export = "run 'iz4 agent install'";

sub fix-the-markers-then($name, $command --> Str) is export {
    "fix the managed-section markers in $name by hand, or remove them, then $command";
}

constant CANNOT-TELL-WHY is export = 'written by an earlier iz4 or edited by hand since';
constant EDITED-BY-HAND  is export = 'edited by hand since it was written';
sub from-an-earlier-iz4($version, $current --> Str) is export { "section v$version from an earlier iz4, v$current is current" }

sub integration-current($name --> Str) is export { "$name: integration installed (current)" }

sub integration-stale($name, $reason, $hint --> Str) is export {
    "$name: integration installed but stale" ~ ($reason ?? " ($reason)" !! '')
        ~ " - $hint to refresh the wording; enforcement comes from hooks, not from this text";
}

sub integration-malformed($name, $hint --> Str) is export { "$name: managed section malformed - fix the markers by hand, or remove them and $hint" }
sub integration-absent($name, $hint --> Str)    is export { "$name: says nothing of the IZ4 yet - $hint" }
sub integration-no-file($name, $hint --> Str)   is export { "$name: no file - $hint" }
