# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Agents;

# What iz4 says under the key 'agents.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'agents.no-prompt-package' =>
        '321 could not write its prompt package: {said}',

    'agents.no-receipt' =>
        '321 gave no receipt',

    'agents.the-agent-stopped-to-ask' =>
        'the agent stopped to ask: {question}',

    'agents.no-question' =>
        '(no question)',

    'agents.the-run-was-refused' =>
        '321 refused the run: {reason}',

    'agents.no-reason' =>
        'no reason',

    'agents.the-agent-run-ended' =>
        'the agent run {status}: ',

    'agents.already-installed' =>
        '321 is already installed at {path}, not by iz4; left as is',

    'agents.not-our-launcher' =>
        'a file named 321 is at {path} and iz4 did not put it there; left as is',

    'agents.none-published-for' =>
        'no published 321 for {kernel} on {hardware}',

    'agents.no-latest-release' =>
        'could not find the latest 321 release at {releases}',

    'agents.the-checksum-did-not-match' =>
        'checksum mismatch for {asset}; nothing was installed',

    'agents.does-not-run-here' =>
        'the published 321 does not run on this system',

    'agents.nowhere-to-install' =>
        'there is nowhere to install it (no HOME, no iz4 on PATH, no IZ4_BIN)',

    'agents.could-not-be-installed' =>
        'the published 321 could not be installed',

    'agents.unknown-version' =>
        '(unknown version)',

    'agents.the-newest-is-too-old' =>
        '321 {version} is the newest published, and driving an agent harness needs {needed} or later',

    'agents.the-one-here-is-too-old' =>
        '; it is {version}, and driving an agent harness needs {needed} or later',

    'agents.a-symlink-outside' =>
        '{name} is a symlink resolving outside the repository ({real}); refusing to write',

    'agents.malformed-markers' =>
        '{name}: malformed {tag} markers ({starts} start, {ends} end); fix the file by hand - nothing was changed',

    'agents.file-state-only' =>
        'this reports file state only - never that an agent read the IZ4, followed it, or that the software conforms',

    'agents.install-claude' =>
        'run \'iz4 agent install claude\'',

    'agents.install-skill' =>
        'run \'iz4 agent install skill\'',

    'agents.install' =>
        'run \'iz4 agent install\'',

    'agents.fix-the-markers-then' =>
        'fix the managed-section markers in {name} by hand, or remove them, then {command}',

    'agents.cannot-tell-why' =>
        'written by an earlier iz4 or edited by hand since',

    'agents.edited-by-hand' =>
        'edited by hand since it was written',

    'agents.from-an-earlier-iz4' =>
        'section v{version} from an earlier iz4, v{current} is current',

    'agents.integration-current' =>
        '{name}: integration installed (current)',

    'agents.integration-malformed' =>
        '{name}: managed section malformed - fix the markers by hand, or remove them and {hint}',

    'agents.integration-absent' =>
        '{name}: says nothing of the IZ4 yet - {hint}',

    'agents.integration-no-file' =>
        '{name}: no file - {hint}',

    # What to say when nothing here can reach an agent.
    'agents.no-agent-runner' =>
        'no agent runner: iz4 runs no agent harness itself. Install 321, an agent launcher ({releases}), or set IZ4_AGENT_CMD to a command of your own that reads the prompt on standard input and prints the reply',

    'agents.integration-stale.integration-installed-but-stale' =>
        '{name}: integration installed but stale',

    # Within integration-stale.
    'agents.integration-stale.to-refresh-the-wording' =>
        ' - {hint} to refresh the wording; enforcement comes from hooks, not from this text',

    # Said by lib/IZ4/Agents/Launcher.rakumod.
    'agents.driver.iz-failed' =>
        '321 iz4 {action} failed: {err}',

    # Said by lib/IZ4/Agents/Launcher.rakumod.
    'agents.launcher-doctor.doctor-failed' =>
        '321 doctor failed: {err}',

    # Said by lib/IZ4/Agents/Launcher.rakumod.
    'agents.driver-lines.not-detected-here' =>
        ' (not detected here)',

    # Said by lib/IZ4/Agents/Launcher.rakumod.
    'agents.agent-label.an-agent-launcher' =>
        '321, an agent launcher ({value})',

    # Said by lib/IZ4/Agents/Launcher.rakumod.
    'agents.agent-label.no-agent-runner' =>
        'no agent runner',

    # Said by lib/IZ4/Agents/Launcher.rakumod.
    'agents.ask-agent.agent-command-failed' =>
        'agent command failed ({command})',

    # Said by lib/IZ4/Agents/Launcher.rakumod.
    'agents.launcher-install.could-not-fetch-from' =>
        'could not fetch {f} from {base}',

;

sub agents-in-english(--> Hash) is export { %in-english }
