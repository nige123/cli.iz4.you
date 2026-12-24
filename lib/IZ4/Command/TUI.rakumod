# Copyright Nige Ltd. Author: Nigel Hamilton.
# `iz4 tui`: the full screen.  A welcome once on a machine, then the home
# screen: the project's promises, the lens on one, and 0 to 4 for what to
# do about it.  `iz4 tui demo` plays a made-up bakery; `iz4 tui welcome`
# shows the welcome again.  Every command still works without it.  `iz4`
# alone opens it too, at a terminal in a project; elsewhere it plays the
# welcome the first time, before its help.
unit module IZ4::Command::TUI;

use IZ4;
use IZ4::CLI::Talk;
use IZ4::TUI::Term;
use IZ4::TUI::Session;
use IZ4::TUI::Welcome;
use IZ4::TUI::Welcome::Once;
use IZ4::TUI::Reading;
use IZ4::TUI::Words;
use IZ4::Words;

sub tui-command(Str :$file, Bool :$demo = False, Bool :$welcome = False) is export {
    return refuse-plainly(phrase('tui.not-here')) unless screen-supported();
    return Session.new(:demo).run if $demo;
    my IO::Path $iz4 = (try resolve-target($file)) // IO::Path;
    return refuse-plainly(phrase('tui.there-is-no-iz4-yet')) without $iz4;
    Session.new(:$iz4, :$welcome).run;
}

#| Whether `iz4` alone opens the full screen here: a terminal that can
#| show it, in a project with an IZ4.
sub the-full-screen-fits-here(--> Bool) is export {
    screen-supported() && (try resolve-target()).defined;
}

#| The welcome, the first time iz4 is run alone at a terminal: with the
#| project here, if there is one, and its promises as last checked.
sub welcome-the-first-time-here() is export {
    return unless screen-supported();
    return if welcomed-before();
    my $iz4  = try resolve-target();
    my $home = $iz4 ?? (try home-from($iz4)) !! Nil;
    welcome-the-first-time($home ?? greeting-for($home) !! Greeting.new);
}

sub refuse-plainly(Str $why) {
    note $why;
    exit 1;
}
