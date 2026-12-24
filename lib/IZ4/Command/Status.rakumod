# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 status: one screen that says where things stand.
unit module IZ4::Command::Status;

use IZ4::Settings;
use IZ4;
use IZ4::Register;
use IZ4::CLI::Screen;
use IZ4::CLI::Talk;
use IZ4::Command::Status::Standing;
use IZ4::Command::Status::Words;
use IZ4::Words;

#| One screen: where things stand.  The foundation, each invariant with its
#| mark, what is staged and whether it changes a commitment, how agents are
#| wired, and the one command that comes next.  It runs the tests that
#| name invariants (the one slow part; --no-checks reads the last run) and
#| says what it checked, which is file facts and test results, never that
#| the software is safe.
sub status-command(Bool :$json = False, Bool :$checks = True, Bool :$no-checks = False, Bool :$recheck = False,
                   Int :$timeout = CHECK-TIMEOUT, Str :$check-cmd, Str :$file, Bool :brief($brief-flag) = False) is export {
    my $brief = brief-wanted($brief-flag) && !$json;
    two-machine-forms() if $json and $brief-flag;
    my IO::Path $path = (try resolve-target($file)) // IO::Path;
    return say-there-is-no-iz4(:$json, :$brief) without $path;

    # --no-checks reads as a person writes it; --/checks is Raku's spelling
    my $standing = Standing.new(:$path, :doc(check-doc($path)), :checks-wanted($checks && !$no-checks), :$recheck,
                                :$timeout, :$check-cmd, :quiet($json || ($brief && !$*OUT.t)));

    # the title first, so the screen begins with it; the tests report under it while they run and clear the line when done
    my $sc = Screen.new(:command<status>, :context("{display-name($path)}, {$standing.in-words}"));
    if none($json, $brief) {
        say $sc.title-line;
        say '';
    }

    $standing.recall-or-run-the-tests;
    $standing.read-the-marks;
    $standing.look-at-this-change;
    $standing.hear-about-the-wiring;
    $standing.fill($sc);
    print $sc.render(form-of(:$json, :$brief), :!title);
    0;
}

sub say-there-is-no-iz4(Bool :$json, Bool :$brief --> Int) {
    if $brief { note phrase('status.no-iz4-on-brief'); return 0 }
    if $json  { say json-encode(%( schema => 'iz4-status/1', iz4 => %( present => False ), next => ('iz4 init',).List )); return 0 }
    calm(phrase('status.no-iz4-here'), phrase('status.nothing-says'), :next(['init' => 'start one']));
    0;
}
