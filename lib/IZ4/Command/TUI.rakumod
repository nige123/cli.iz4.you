# `iz4 tui`: the full screen.  A welcome once on a machine, then the home
# screen: the project's promises, the lens on one, and 0 to 4 for what to
# do about it.  `iz4 tui demo` plays a made-up bakery; `iz4 tui welcome`
# shows the welcome again.  Every command still works without it.
unit module IZ4::Command::TUI;

use IZ4;
use IZ4::CLI::Talk;
use IZ4::TUI::Term;
use IZ4::TUI::Session;
use IZ4::TUI::Words;

sub tui-command(Str :$file, Bool :$demo = False, Bool :$welcome = False) is export {
    return refuse-plainly(NOT-HERE) unless screen-supported();
    return Session.new(:demo).run if $demo;
    my IO::Path $iz4 = (try resolve-target($file)) // IO::Path;
    return refuse-plainly(THERE-IS-NO-IZ4-YET) without $iz4;
    Session.new(:$iz4, :$welcome).run;
}

sub refuse-plainly(Str $why) {
    note $why;
    exit 1;
}
