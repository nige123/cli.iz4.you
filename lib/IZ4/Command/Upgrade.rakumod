# iz4 upgrade: bring iz4, and the 321 it installed, to the latest version.
unit module IZ4::Command::Upgrade;

use IZ4;
use IZ4::Help;
use IZ4::Launcher;
use IZ4::CLI::Talk;

sub upgrade-command(Bool :$check = False) is export {
    head('upgrade', $check ?? 'is there a newer iz4?' !! 'bring iz4 to the latest version');
    my %u = self-update(:$check);
    my sub commits() { say "    $_" for %u<commits>.head(8); say "    ..." if %u<commits> > 8 }
    my $rc = do given %u<state> {
        when 'current'  { say pretty("  ✓ iz4 is up to date ({VERSION}, {%u<from>})."); 0 }
        when 'behind'   { say "  iz4 is {%u<n>} commit{%u<n> == 1 ?? '' !! 's'} behind; 'iz4 upgrade' fetches:"; commits(); say ''; say next-line('iz4 upgrade'); 0 }
        when 'updated'  { say pretty("  ✓ Upgraded iz4 from {%u<from>} to {%u<to>} ({%u<n>} commit{%u<n> == 1 ?? '' !! 's'}):"); commits();
                          say "    The one it replaced is kept at {%u<kept>}." if %u<kept>;
                          say "    The file matched the sha256 its release publishes: the download is whole. That does not say who built it." if %u<sha256>;
                          0 }
        when 'managed'  { say %u<note>; 0 }
        default         { note %u<note>; 1 }
    };
    # 321, when iz4 installed it, is kept current too; one someone else installed is left alone.
    # A source install runs the checkout's bin/iz4 through a launcher script on PATH, so
    # the marker is looked for beside that script as well as beside the program itself.
    my $bin-dir = launcher-owner-dir();
    if $bin-dir.defined {
        my %l = launcher-install(:$bin-dir, :$check);
        given %l<state> {
            when 'current' { say "321.do, an agent launcher, is up to date ({%l<version>})." }
            when 'behind'  { say "321.do, an agent launcher, is behind: {%l<version>} installed, {%l<tag>} published; 'iz4 upgrade' fetches it." }
            when 'updated' { say "Upgraded 321.do, an agent launcher, from {%l<from>} to {%l<version>}." }
            when 'installed' { say "Installed 321.do, an agent launcher ({%l<version>}) at {%l<path>}." }
            default        { note "321.do: {%l<note>}" }
        }
    }
    $rc;
}
