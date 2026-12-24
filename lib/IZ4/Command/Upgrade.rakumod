# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 upgrade: bring iz4, and the 321 it installed, to the latest version.
unit module IZ4::Command::Upgrade;

use IZ4::Settings;
use IZ4;
use IZ4::CLI::Help;
use IZ4::Agents::Launcher;
use IZ4::CLI::Talk;
use IZ4::Command::Upgrade::Words;
use IZ4::Words;

sub upgrade-command(Bool :$check = False) is export {
    head('upgrade', what-upgrade-does(:$check));
    my $rc = say-what-became-of-iz4(self-update(:$check));
    keep-the-launcher-current(:$check);
    $rc;
}

sub say-what-became-of-iz4(%update --> Int) {
    my $commits = counted(%update<n> // 0, 'commit');
    do given %update<state> {
        when 'current' { say pretty(phrase('upgrade.up-to-date', version => VERSION, from => %update<from>)); 0 }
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
    say phrase('upgrade.behind-by', commits => $commits);
    list-the-commits(%update);
    say '';
    say next-line('iz4 upgrade');
}

sub say-it-was-upgraded(%update, Str $commits) {
    say pretty(phrase('upgrade.upgraded', from => %update<from>, to => %update<to>, commits => $commits));
    list-the-commits(%update);
    say phrase('upgrade.the-old-one-is-kept', kept => %update<kept>) if %update<kept>;
    say phrase('upgrade.the-download-is-whole') if %update<sha256>;
}

#| 321, when iz4 installed it, is kept current too; one someone else
#| installed is left alone.  A source install runs the checkout's bin/iz4
#| through a launcher script on PATH, so the marker is looked for beside
#| that script as well as beside the program itself.
sub keep-the-launcher-current(Bool :$check) {
    my $bin-dir = launcher-owner-dir();
    return without $bin-dir;
    my %launcher = launcher-install(:$bin-dir, :$check);
    my $said = the-launcher(%launcher);
    %launcher<state> eq any(<current behind updated installed>) ?? say($said) !! note($said);
}
