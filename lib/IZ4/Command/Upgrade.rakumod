# iz4 upgrade: bring iz4, and the 321 it installed, to the latest version.
unit module IZ4::Command::Upgrade;

use IZ4::Settings;
use IZ4;
use IZ4::CLI::Help;
use IZ4::Agents::Launcher;
use IZ4::CLI::Talk;

sub upgrade-command(Bool :$check = False) is export {
    head('upgrade', $check ?? 'is there a newer iz4?' !! 'bring iz4 to the latest version');
    my $rc = say-what-became-of-iz4(self-update(:$check));
    keep-the-launcher-current(:$check);
    $rc;
}

sub say-what-became-of-iz4(%update --> Int) {
    my $commits = counted(%update<n> // 0, 'commit');
    do given %update<state> {
        when 'current' { say pretty("  ✓ iz4 is up to date ({VERSION}, {%update<from>})."); 0 }
        when 'behind'  { say-it-is-behind(%update, $commits); 0 }
        when 'updated' { say-it-was-upgraded(%update, $commits); 0 }
        when 'managed' { say %update<note>; 0 }
        default        { note %update<note>; 1 }
    }
}

#| The newest few of the commits an upgrade brings.
sub list-the-commits(%update) {
    say "    $_" for %update<commits>.head(UPDATE-COMMITS-SHOWN);
    say "    ..." if %update<commits> > 8;
}

sub say-it-is-behind(%update, Str $commits) {
    say "  iz4 is $commits behind; 'iz4 upgrade' fetches:";
    list-the-commits(%update);
    say '';
    say next-line('iz4 upgrade');
}

sub say-it-was-upgraded(%update, Str $commits) {
    say pretty("  ✓ Upgraded iz4 from {%update<from>} to {%update<to>} ($commits):");
    list-the-commits(%update);
    say "    The one it replaced is kept at {%update<kept>}." if %update<kept>;
    say "    The file matched the sha256 its release publishes: the download is whole. That does not say who built it." if %update<sha256>;
}

#| 321, when iz4 installed it, is kept current too; one someone else
#| installed is left alone.  A source install runs the checkout's bin/iz4
#| through a launcher script on PATH, so the marker is looked for beside
#| that script as well as beside the program itself.
sub keep-the-launcher-current(Bool :$check) {
    my $bin-dir = launcher-owner-dir();
    return without $bin-dir;
    my %launcher = launcher-install(:$bin-dir, :$check);
    given %launcher<state> {
        when 'current'   { say "321.do, an agent launcher, is up to date ({%launcher<version>})." }
        when 'behind'    { say "321.do, an agent launcher, is behind: {%launcher<version>} installed, {%launcher<tag>} published; 'iz4 upgrade' fetches it." }
        when 'updated'   { say "Upgraded 321.do, an agent launcher, from {%launcher<from>} to {%launcher<version>}." }
        when 'installed' { say "Installed 321.do, an agent launcher ({%launcher<version>}) at {%launcher<path>}." }
        default          { note "321.do: {%launcher<note>}" }
    }
}
