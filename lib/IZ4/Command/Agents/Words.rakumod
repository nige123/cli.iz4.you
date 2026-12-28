# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 agent install` and `iz4 agent status` say: which
# sentence is said, and what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Agent.rakumod, each under a key that begins 'agent.',
# so they can be read, rewritten and translated as writing.
unit module IZ4::Command::Agents::Words;

use IZ4::Words;

use IZ4::Agents::Launcher;     # the oldest 321 that can drive a harness, and where to get one

# ------------------------------------------------------------ agent install

sub only-encourage(Bool :$hooks-wired --> Str) is export {
    phrase('agent.only-encourage.these-integrations-only-encourage')
        ~ ($hooks-wired ?? phrase('agent.only-encourage.a-hook-can-prove') !! '.');
}

sub hooks-are-the-drivers-job() is export { phrase('agent.hooks-are-the-drivers-job', driver-min-version => DRIVER-MIN-VERSION, launcher-releases => LAUNCHER-RELEASES) }

#| What is said when hooks are asked for and nothing here knows a harness.
sub no-driver-here($launcher-version --> List) is export {
    (phrase('agent.no-driver-here.hooks-not-installed'),
     phrase('agent.no-driver-here.iz-defines-the-invariant'),
     ($launcher-version.defined
         ?? phrase('agent.no-driver-here.no-environment-driver-is', launcher-version => $launcher-version, driver-min-version => DRIVER-MIN-VERSION)
         !! phrase('agent.no-driver-here.no-environment-driver-is-2')),
     phrase('agent.no-driver-here.install-or-later-then', driver-min-version => DRIVER-MIN-VERSION, launcher-releases => LAUNCHER-RELEASES),
     phrase('agent.no-driver-here.any-other-environment-can')).List;
}

# ------------------------------------------------------------ agent status

sub the-iz4-is($name, Bool :$valid, :$errors --> Str) is export {
    phrase('agent.the-iz4-is.iz', name => $name) ~ ($valid ?? 'valid' !! phrase('agent.the-iz4-is.invalid-errors-run-iz', errors => $errors));
}

sub too-old-to-wire($version --> Str) is export {
    phrase('agent.too-old-to-wire.is-installed-but-wiring', version => $version, driver-min-version => DRIVER-MIN-VERSION)
        ~ phrase('agent.too-old-to-wire.iz-wires-none');
}

sub no-launcher($own-agent --> Str) is export {
    phrase('agent.no-launcher.an-agent-launcher-is')
        ~ ($own-agent ?? phrase('agent.no-launcher.agent-prompts-go-to', own-agent => $own-agent)
                      !! phrase('agent.no-launcher.suggest-review-and-test'))
        ~ phrase('agent.no-launcher.drivers-wire-agents');
}

sub what-is-wired($version --> List) is export {
    (phrase('agent.what-is-wired.an-agent-launcher-is', version => $version),
     phrase('agent.what-is-wired.and-it-drives-iz'));
}
