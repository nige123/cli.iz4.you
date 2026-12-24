# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::LegacyHook;

# What iz4 says under the key 'legacy-hook.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'legacy-hook.the-hook-failed' =>
        'iz4: {why}' ~ "\n" ~ '',

    'legacy-hook.delivered-at-session-start' =>
        'the packet is delivered at session start',

    'legacy-hook.one-edit-is-refused' =>
        'one edit made before it is refused',

    'legacy-hook.the-packet-at-session-start' =>
        'The IZ4 packet for this repository, loaded by the session-start hook. Read it before planning or changing anything; it is delivered again after a compaction.' ~ "\n" ~ "\n",

    'legacy-hook.the-packet-was-not-delivered' =>
        'iz4: this repository keeps an IZ4, and the packet had not been delivered to this session. Here it is; read it, then make the change.' ~ "\n" ~ "\n" ~ '{packet}',

    'legacy-hook.the-legacy-hooks.claude-code-hooks-active' =>
        'Claude Code hooks: active ({events})',

    # Within the-legacy-hooks.
    'legacy-hook.the-legacy-hooks.managed-by-legacy-iz' =>
        '  Managed by: legacy IZ4 wiring ({settings}, written by an earlier iz4; left exactly as it is)',

    # Within the-legacy-hooks.
    'legacy-hook.the-legacy-hooks.enforcement-aware-no-action' =>
        '  Enforcement: AWARE ({does}; no action and no change is checked)',

    # Within the-legacy-hooks.
    'legacy-hook.the-legacy-hooks.migration' =>
        '  Migration: {migration}',

;

sub legacy-hook-in-english(--> Hash) is export { %in-english }
