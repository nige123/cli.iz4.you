# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what the agent conveniences say: reaching an agent through 321,
# installing 321, and the instruction files iz4 keeps a section in: which
# sentence is said, and what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Agents.rakumod, each under a key that begins 'agents.',
# so they can be read, rewritten and translated as writing.
unit module IZ4::Agents::Words;

use IZ4::Words;

# ------------------------------------------------------------ asking an agent through 321

#| What to say when nothing here can reach an agent.
sub no-agent-runner($releases --> Str) is export {
    phrase('agents.no-agent-runner', releases => $releases);
}

# ------------------------------------------------------------ the instruction files

sub integration-stale($name, $reason, $hint --> Str) is export {
    phrase('agents.integration-stale.integration-installed-but-stale', name => $name) ~ ($reason ?? " ($reason)" !! '')
        ~ phrase('agents.integration-stale.to-refresh-the-wording', hint => $hint);
}
