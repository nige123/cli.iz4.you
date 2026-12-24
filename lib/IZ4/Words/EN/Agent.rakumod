# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Agent;

# What iz4 says under the key 'agent.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'agent.tell-agents-here' =>
        'tell agents here about the IZ4',

    'agent.advisory-by-default' =>
        'hooks: installing the advisory set by default, since an agent harness is in use here (--/hooks to skip, --strict to add the gates)',

    'agent.where-it-landed' =>
        '  {mark} {what}: {state}',

    'agent.driver-installed' =>
        '321 {version} installed at {path}: the environment driver iz4 uses to wire a harness.',

    'agent.driver-updated' =>
        '321 updated from {from} to {version} at {path}.',

    'agent.driver-note' =>
        '321: {note}',

    'agent.hooks-via' =>
        'hooks via 321 {version}, for every harness it knows:',

    'agent.can-adopt-now' =>
        '321 {version} can adopt this wiring: 321 iz4 install',

    'agent.no-iz4-found' =>
        '  IZ4: none found in this directory or its parents',

    'agent.status-failed' =>
        '321 is installed at {driver} but \'321 iz4 status\' failed',

    'agent.only-encourage.these-integrations-only-encourage' =>
        'These integrations only encourage adherence in tools that load them',

    # Within only-encourage.
    'agent.only-encourage.a-hook-can-prove' =>
        '; a hook can prove the packet was delivered and a report written, never that an invariant was honoured.',

    'agent.earlier-hooks-untouched' =>
        'hooks: the Claude Code hooks an earlier iz4 wrote ({legacy}) are untouched and still active; 321 {driver-min-version} or later can adopt them (321 iz4 install)',

    'agent.hooks-are-the-drivers-job' =>
        'hooks: none installed. Driving an agent harness is 321\'s job: with 321 {driver-min-version} or later ({launcher-releases}), run 321 iz4 install',

    # What is said when hooks are asked for and nothing here knows a harness.
    'agent.no-driver-here.hooks-not-installed' =>
        'hooks: not installed.',

    # Within no-driver-here.
    'agent.no-driver-here.iz-defines-the-invariant' =>
        '  IZ4 defines the invariant checks but does not install agent-environment hooks directly.',

    # Within no-driver-here.
    'agent.no-driver-here.no-environment-driver-is' =>
        '  No environment driver is available: the 321 here is {launcher-version}, and wiring a harness needs {driver-min-version} or later.',

    # Within no-driver-here.
    'agent.no-driver-here.no-environment-driver-is-2' =>
        '  No environment driver is available.',

    # Within no-driver-here.
    'agent.no-driver-here.install-or-later-then' =>
        '  Install 321 {driver-min-version} or later ({launcher-releases}), then run: 321 iz4 install',

    # Within no-driver-here.
    'agent.no-driver-here.any-other-environment-can' =>
        '  Any other environment can call iz4 itself: iz4 context, iz4 check action, iz4 check change, iz4 verify (docs/drivers.md).',

    # Within no-driver-here.
    'agent.no-driver-here.the-claude-code-hooks' =>
        '  The Claude Code hooks an earlier iz4 wrote here ({legacy}) are untouched and still active.',

    'agent.can-adopt-later.or-later-can-adopt' =>
        '321 {driver-min-version} or later can adopt this wiring; ',

    # Within can-adopt-later.
    'agent.can-adopt-later.the-here-is' =>
        'the 321 here is {launcher-version}',

    # Within can-adopt-later.
    'agent.can-adopt-later.no-is-installed' =>
        'no 321 is installed',

    # Within can-adopt-later.
    'agent.can-adopt-later.nothing-needs-doing-until' =>
        '. Nothing needs doing until then.',

    'agent.the-iz4-is.iz' =>
        '  IZ4: {name} - ',

    # Within the-iz4-is.
    'agent.the-iz4-is.invalid-errors-run-iz' =>
        'INVALID ({errors} errors - run \'iz4 check\')',

    'agent.too-old-to-wire.is-installed-but-wiring' =>
        '321 {version} is installed, but wiring a harness needs {driver-min-version} or later',

    # Within too-old-to-wire.
    'agent.too-old-to-wire.iz-finds-no-hooks' =>
        ': iz4 finds no hooks of its own here, and wires none itself',

    'agent.no-launcher.an-agent-launcher-is' =>
        '  321, an agent launcher, is not installed: ',

    # Within no-launcher.
    'agent.no-launcher.agent-prompts-go-to' =>
        'agent prompts go to your IZ4_AGENT_CMD ({own-agent})',

    # Within no-launcher.
    'agent.no-launcher.suggest-review-and-test' =>
        'suggest, review and test drafting need it, or your own IZ4_AGENT_CMD',

    # Within no-launcher.
    'agent.no-launcher.and-iz-finds-no' =>
        ', and iz4 finds no hooks of its own here (iz4 leaves agent environments to a driver: docs/drivers.md)',

    'agent.what-is-wired.an-agent-launcher-is' =>
        '321 {version}, an agent launcher, is installed: agent runs, suggest, review and test drafting go through it,',

    # Within what-is-wired.
    'agent.what-is-wired.and-it-drives-iz' =>
        'and it drives iz4 in every harness it knows and says how strongly it is enforced:',

;

sub agent-in-english(--> Hash) is export { %in-english }
