# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 upgrade` says: which sentence is said, and what goes
# in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Upgrade.rakumod, each under a key that begins
# 'upgrade.', so they can be read, rewritten and translated as writing.
unit module IZ4::Command::Upgrade::Words;

use IZ4::Words;

sub what-upgrade-does(Bool :$check --> Str) is export { $check ?? phrase('upgrade.what-upgrade-does.is-there-a-newer') !! phrase('upgrade.what-upgrade-does.bring-iz-to-the') }

#| What became of 321, when iz4 is the one that installed it.
sub the-launcher(%launcher --> Str) is export {
    given %launcher<state> {
        when 'current'   { phrase('upgrade.the-launcher.do-an-agent-launcher', launcher => %launcher<version>) }
        when 'behind'    { phrase('upgrade.the-launcher.do-an-agent-launcher-2', launcher => %launcher<version>, launcher-tag => %launcher<tag>) }
        when 'updated'   { phrase('upgrade.the-launcher.upgraded-do-an-agent', launcher => %launcher<from>, launcher-version => %launcher<version>) }
        when 'installed' { phrase('upgrade.the-launcher.installed-do-an-agent', launcher => %launcher<version>, launcher-path => %launcher<path>) }
        default          { phrase('upgrade.the-launcher.do', launcher => %launcher<note>) }
    }
}
