# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what the wiring an earlier iz4 wrote says: the packet it
# delivers, the edit it refuses once, how it is described: which sentence
# is said, and what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/LegacyHook.rakumod, each under a key that begins
# 'legacy-hook.', so they can be read, rewritten and translated as
# writing.
unit module IZ4::Agents::LegacyHook::Words;

use IZ4::Words;

sub the-packet-at-session-start($packet --> Str) is export {
    phrase('legacy-hook.the-packet-at-session-start')
    ~ $packet;
}

sub the-packet-was-not-delivered($packet --> Str) is export {
    phrase('legacy-hook.the-packet-was-not-delivered', packet => $packet);
}

sub the-legacy-hooks(@events, $settings, @does, $migration --> List) is export {
    (phrase('legacy-hook.the-legacy-hooks.claude-code-hooks-active', events => @events.join(', ')),
     phrase('legacy-hook.the-legacy-hooks.managed-by-legacy-iz', settings => $settings),
     phrase('legacy-hook.the-legacy-hooks.enforcement-aware-no-action', does => @does.join('; ')),
     phrase('legacy-hook.the-legacy-hooks.migration', migration => $migration)).List;
}
