# The welcome: iz4 counts from zero into its mark.  0 to 4 each bring one
# foundation invariant to its place: humans first at the heart, then do no
# harm, human agency, honesty and binding at the four corners.  The frame
# draws between them, the whole mark beats once, iz4 says what it is for
# and what the last check showed of the person's own promises, and then
# the home screen takes over with the mark in its corner.
#
# A frame is a pure function of the time since the welcome began, so a
# slow terminal drops frames and never falls behind, and a test asks for
# any moment.  Nothing here reads the clock, the keys or the disk, and it
# runs nothing: a promise is shown held only if its last check said so.
unit module IZ4::TUI::Welcome;

use IZ4::Settings;
use IZ4::TUI::Term;
use IZ4::TUI::Mark;
use IZ4::TUI::Words;

#| What the welcome may say: the project, the person, and what the last
#| run of the tests showed (never more).
class Greeting is export {
    has Str $.domain = '';
    has Str $.person = '';
    has Int $.held   = 0;     # held when last checked
    has Int $.others = 0;     # the rest: broken, not checked, or with no test
}

#| Whether the person asked for less motion: the brand is shown still.
sub less-motion(--> Bool) is export {
    my $v = (%*ENV<IZ4_MOTION> // '').lc;
    so $v eq '0' | 'no' | 'off';
}

#| How long the welcome runs, in milliseconds, before home takes over.
sub welcome-length(--> Int) is export { less-motion() ?? WELCOME-STILL !! WELCOME-LAND }

#| Draw the welcome as it is at a moment, in milliseconds from its start.
sub draw-welcome(Canvas $cv, Int $ms, Greeting $g) is export {
    $cv.clear;
    return draw-brand($cv, $g)        if less-motion() || $ms >= WELCOME-BRAND;
    return draw-whole($cv, $ms)       if $ms >= WELCOME-WHOLE;
    draw-building($cv, $ms);
}

# ------------------------------------------------------------ the count

#| 0 to 4, a beat apart, each placing one of the five; then the frame.
sub draw-building(Canvas $cv, Int $ms) {
    my $placed = ($ms div WELCOME-BEAT) min 4;
    my $framed = $ms >= WELCOME-FRAME;
    my @show   = |(0..$placed), |('frame' xx $framed);
    my ($top, $left) = mark-origin($cv, MARK-LARGE);
    draw-mark($cv, $top, $left, MARK-LARGE, :@show);
    label($cv, $_, $top, $left, $framed) for 0..$placed;
}

#| Each of the five named beside its place: its number in green, its name.
sub label(Canvas $cv, Int $part, Int $top, Int $left, Bool $quiet) {
    my $words = FOUNDATION-WORDS[$part];
    my $style = $quiet ?? 'dim' !! '';
    my ($r, $c) = middle-of(MARK-LARGE, $part);
    given $part {
        when 0  { my $at = ($cv.cols - text-width("0  $words")) div 2;
                  $cv.put($top + mark-rows(MARK-LARGE) + 1, $at, '0', 'green+bold');
                  $cv.put($top + mark-rows(MARK-LARGE) + 1, $at + 3, $words, $style) }
        when 4  { my $at = $left + $c - 4 - text-width("4  $words");
                  $cv.put($top + $r, $at, '4', 'green+bold');
                  $cv.put($top + $r, $at + 3, $words, $style) }
        default { $cv.put($top + $r, $left + $c + 5, ~$part, 'green+bold');
                  $cv.put($top + $r, $left + $c + 8, $words, $style) }
    }
}

# ------------------------------------------------------------ the beat

#| The whole mark, alone; its corners light brighter for one beat.
sub draw-whole(Canvas $cv, Int $ms) {
    my $beat = $ms < WELCOME-WHOLE + 300;
    my ($top, $left) = mark-origin($cv, MARK-LARGE);
    my $corner = $beat ?? 'bright+bold' !! 'green+bold';
    draw-mark($cv, $top + 1, $left, MARK-LARGE, :style(-> $part { $part ~~ Int && $part > 0 ?? $corner !! 'bold' }));
}

# ------------------------------------------------------------ the brand

#| The mark under the brand: iz4, what it is for, the person, and their
#| promises as the last check left them.
sub draw-brand(Canvas $cv, Greeting $g) {
    my ($top, $left) = mark-origin($cv, MARK-SMALL);
    draw-mark($cv, $top, $left, MARK-SMALL);
    my $r = $top + mark-rows(MARK-SMALL) + 1;
    $cv.centre($r,     'iz4', 'bold');
    $cv.centre($r + 1, STRAPLINE);
    $cv.centre($r + 3, welcome-to($g.domain, $g.person), 'dim');
    return $cv.centre($r + 4, FIRST-PROMISE-AWAY) unless $g.held + $g.others;
    draw-promise-marks($cv, $r + 4, $g);
}

#| One diamond a promise, closed for each held when last checked.
sub draw-promise-marks(Canvas $cv, Int $r, Greeting $g) {
    my $marks = ('◆' xx ($g.held min 12)).join(' ');
    my $open  = ('◇' xx ($g.others min 12)).join(' ');
    my $said  = as-last-checked($g.held, $g.others);
    my $width = text-width(($marks, $open).grep(*.chars).join(' ') ~ "   $said");
    my $c = ($cv.cols - $width) div 2;
    $c = $cv.put($r, $c, $marks, 'green') if $marks;
    $c = $cv.put($r, $c + ($marks ?? 1 !! 0), $open, 'dim') if $open;
    $cv.put($r, $c + 3, $said, 'dim');
}

#| Where the mark's top left goes so it sits in the middle, a little high.
sub mark-origin(Canvas $cv, Int $n --> List) {
    my $rows = mark-rows($n);
    (((($cv.rows - $rows) div 2) - 2) max 0, ($cv.cols - $n) div 2);
}
