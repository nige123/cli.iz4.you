# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the IZ4 wiring an earlier iz4 wrote says, in its own words: the
# packet it delivers, the edit it refuses once, and how it is described to
# a person.  The sentences live here, apart from the logic that chooses
# them: lib/IZ4/Agents/LegacyHook.rakumod.  This module uses nothing of
# iz4's own.
unit module IZ4::Agents::LegacyHook::Words;

sub the-hook-failed($why --> Str) is export { "iz4: $why\n" }

sub the-packet-at-session-start($packet --> Str) is export {
    "The IZ4 packet for this repository, loaded by the session-start hook. "
    ~ "Read it before planning or changing anything; it is delivered again after a compaction.\n\n"
    ~ $packet;
}

sub the-packet-was-not-delivered($packet --> Str) is export {
    "iz4: this repository keeps an IZ4, and the packet had not been delivered to this session. "
    ~ "Here it is; read it, then make the change.\n\n$packet";
}

constant DELIVERED-AT-SESSION-START is export = 'the packet is delivered at session start';
constant ONE-EDIT-IS-REFUSED        is export = 'one edit made before it is refused';

sub the-legacy-hooks(@events, $settings, @does, $migration --> List) is export {
    ("Claude Code hooks: active ({@events.join(', ')})",
     "  Managed by: legacy IZ4 wiring ($settings, written by an earlier iz4; left exactly as it is)",
     "  Enforcement: AWARE ({@does.join('; ')}; no action and no change is checked)",
     "  Migration: $migration").List;
}
