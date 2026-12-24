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

sub earlier-hooks-untouched(@legacy --> Str) is export {
    phrase('agent.earlier-hooks-untouched', legacy => @legacy.join(', '), driver-min-version => DRIVER-MIN-VERSION);
}

sub hooks-are-the-drivers-job() is export { phrase('agent.hooks-are-the-drivers-job', driver-min-version => DRIVER-MIN-VERSION, launcher-releases => LAUNCHER-RELEASES) }

#| What is said when hooks are asked for and nothing here knows a harness.
sub no-driver-here($launcher-version, @legacy --> List) is export {
    (phrase('agent.no-driver-here.hooks-not-installed'),
     phrase('agent.no-driver-here.iz-defines-the-invariant'),
     ($launcher-version.defined
         ?? phrase('agent.no-driver-here.no-environment-driver-is', launcher-version => $launcher-version, driver-min-version => DRIVER-MIN-VERSION)
         !! phrase('agent.no-driver-here.no-environment-driver-is-2')),
     phrase('agent.no-driver-here.install-or-later-then', driver-min-version => DRIVER-MIN-VERSION, launcher-releases => LAUNCHER-RELEASES),
     phrase('agent.no-driver-here.any-other-environment-can'),
     |(phrase('agent.no-driver-here.the-claude-code-hooks', legacy => @legacy.join(', ')) if @legacy)).List;
}

# ------------------------------------------------------------ agent status

sub can-adopt-later($launcher-version --> Str) is export {
    phrase('agent.can-adopt-later.or-later-can-adopt', driver-min-version => DRIVER-MIN-VERSION)
        ~ ($launcher-version.defined ?? phrase('agent.can-adopt-later.the-here-is', launcher-version => $launcher-version) !! phrase('agent.can-adopt-later.no-is-installed'))
        ~ phrase('agent.can-adopt-later.nothing-needs-doing-until');
}

sub the-iz4-is($name, Bool :$valid, :$errors --> Str) is export {
    phrase('agent.the-iz4-is.iz', name => $name) ~ ($valid ?? 'valid' !! phrase('agent.the-iz4-is.invalid-errors-run-iz', errors => $errors));
}

sub too-old-to-wire($version, Bool :$legacy --> Str) is export {
    phrase('agent.too-old-to-wire.is-installed-but-wiring', version => $version, driver-min-version => DRIVER-MIN-VERSION)
        ~ ($legacy ?? '' !! phrase('agent.too-old-to-wire.iz-finds-no-hooks'));
}

sub no-launcher($own-agent, Bool :$legacy --> Str) is export {
    phrase('agent.no-launcher.an-agent-launcher-is')
        ~ ($own-agent ?? phrase('agent.no-launcher.agent-prompts-go-to', own-agent => $own-agent)
                      !! phrase('agent.no-launcher.suggest-review-and-test'))
        ~ ($legacy ?? '' !! phrase('agent.no-launcher.and-iz-finds-no'));
}

sub what-is-wired($version --> List) is export {
    (phrase('agent.what-is-wired.an-agent-launcher-is', version => $version),
     phrase('agent.what-is-wired.and-it-drives-iz'));
}
