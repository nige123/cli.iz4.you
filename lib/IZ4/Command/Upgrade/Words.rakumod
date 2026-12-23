# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 upgrade' says, in its own words.  The sentences live here, apart
# from the logic that chooses them: lib/IZ4/Command/Upgrade.rakumod fetches
# the release and decides which one is said.  What a release or 321 reports
# is said as it came, so these take any value.  A sentence with something
# in it is a sub named for the moment it is said; a sentence that never
# changes is a constant.
unit module IZ4::Command::Upgrade::Words;

sub what-upgrade-does(Bool :$check --> Str) is export { $check ?? 'is there a newer iz4?' !! 'bring iz4 to the latest version' }

sub up-to-date($version, $from --> Str)       is export { "  ✓ iz4 is up to date ($version, $from)." }
sub behind-by($commits --> Str)               is export { "  iz4 is $commits behind; 'iz4 upgrade' fetches:" }
sub upgraded($from, $to, $commits --> Str)    is export { "  ✓ Upgraded iz4 from $from to $to ($commits):" }
sub the-old-one-is-kept($kept --> Str)        is export { "    The one it replaced is kept at $kept." }

constant THE-DOWNLOAD-IS-WHOLE is export =
    '    The file matched the sha256 its release publishes: the download is whole. That does not say who built it.';

#| What became of 321, when iz4 is the one that installed it.
sub the-launcher(%launcher --> Str) is export {
    given %launcher<state> {
        when 'current'   { "321.do, an agent launcher, is up to date ({%launcher<version>})." }
        when 'behind'    { "321.do, an agent launcher, is behind: {%launcher<version>} installed, {%launcher<tag>} published; 'iz4 upgrade' fetches it." }
        when 'updated'   { "Upgraded 321.do, an agent launcher, from {%launcher<from>} to {%launcher<version>}." }
        when 'installed' { "Installed 321.do, an agent launcher ({%launcher<version>}) at {%launcher<path>}." }
        default          { "321.do: {%launcher<note>}" }
    }
}
