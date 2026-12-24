# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Upgrade;

# What iz4 says under the key 'upgrade.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'upgrade.up-to-date' =>
        '  ✓ iz4 is up to date ({version}, {from}).',

    'upgrade.behind-by' =>
        '  iz4 is {commits} behind; \'iz4 upgrade\' fetches:',

    'upgrade.upgraded' =>
        '  ✓ Upgraded iz4 from {from} to {to} ({commits}):',

    'upgrade.the-old-one-is-kept' =>
        '    The one it replaced is kept at {kept}.',

    'upgrade.the-download-is-whole' =>
        '    The file matched the sha256 its release publishes: the download is whole. That does not say who built it.',

    'upgrade.what-upgrade-does.is-there-a-newer' =>
        'is there a newer iz4?',

    # Within what-upgrade-does.
    'upgrade.what-upgrade-does.bring-iz-to-the' =>
        'bring iz4 to the latest version',

    # What became of 321, when iz4 is the one that installed it.
    'upgrade.the-launcher.do-an-agent-launcher' =>
        '321.do, an agent launcher, is up to date ({launcher}).',

    # Within the-launcher.
    'upgrade.the-launcher.do-an-agent-launcher-2' =>
        '321.do, an agent launcher, is behind: {launcher} installed, {launcher-tag} published; \'iz4 upgrade\' fetches it.',

    # Within the-launcher.
    'upgrade.the-launcher.upgraded-do-an-agent' =>
        'Upgraded 321.do, an agent launcher, from {launcher} to {launcher-version}.',

    # Within the-launcher.
    'upgrade.the-launcher.installed-do-an-agent' =>
        'Installed 321.do, an agent launcher ({launcher}) at {launcher-path}.',

    # Within the-launcher.
    'upgrade.the-launcher.do' =>
        '321.do: {launcher}',

;

sub upgrade-in-english(--> Hash) is export { %in-english }
