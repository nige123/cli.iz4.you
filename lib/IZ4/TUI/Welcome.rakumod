# The welcome: iz4 begins with a person, and builds its mark around them.
# The person comes first, at the heart, as 0: humans first.  Then 1 to 4
# each bring one foundation invariant in from its own side to its corner:
# do no harm from above, human agency from the right, honesty from below,
# binding from the left.  When all four are together the frame closes,
# the person becomes the heart of the mark, and the whole mark beats once.
# iz4 says what it is for and what the last check showed of the person's
# own promises, and the home screen takes over with the mark in its corner.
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

#| Ready the welcome before its clock starts: the mark at both its sizes.
sub ready-the-welcome() is export { ready-the-mark($_) for MARK-LARGE, MARK-SMALL }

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

#| The person, then each corner on its way in, then in place.
sub draw-building(Canvas $cv, Int $ms) {
    my ($top, $left) = mark-origin($cv, MARK-LARGE);
    draw-mark($cv, $top, $left, MARK-LARGE, :show(person-by($ms)));
    draw-corner($cv, $ms, $_, $top, $left) for 1..4;
    label($cv, 0, $top, $left);          # last, so honesty passes behind it on its way up
}

#| The parts of the person drawn by now: the head, then the arms, then the legs.
sub person-by(Int $ms --> List) {
    <head arms legs>.head(1 + ($ms div WELCOME-PART) min 3).List;
}

#| One corner: nothing before it sets out, then gliding in from its own
#| side, then in its place with its number and its name beside it.
sub draw-corner(Canvas $cv, Int $ms, Int $k, Int $top, Int $left) {
    my $left-at = $ms - WELCOME-CORNERS - ($k - 1) * WELCOME-BEAT;      # how long since it set out
    return if $left-at < 0;
    my ($down, $across) = still-to-come($k, $left-at);
    draw-mark($cv, $top + $down, $left + $across, MARK-LARGE, :show([$k]));
    label($cv, $k, $top, $left) unless $down || $across;
}

#| How far a corner still has to come, in rows and columns: it slows as it
#| arrives, and is home once its glide is over.
sub still-to-come(Int $k, Int $ms --> List) {
    my $t    = ($ms / WELCOME-GLIDE) min 1;
    my $left = (1 - $t) ** 2;
    my ($rows, $cols) = (GLIDE-ROWS * $left).round, (GLIDE-COLS * $left).round;
    given $k {
        when 1  { (-$rows, 0) }      # do no harm, from above
        when 2  { (0, $cols)  }      # human agency, from the right
        when 3  { ($rows, 0)  }      # honesty, from below
        default { (0, -$cols) }      # binding, from the left
    }
}

#| Each of the five named beside its place: its number in green, its name.
sub label(Canvas $cv, Int $part, Int $top, Int $left) {
    my $words = FOUNDATION-WORDS[$part];
    my ($r, $c) = middle-of(MARK-LARGE, $part);
    given $part {
        when 0  { say-under-the-mark($cv, $top, "0  $words") }
        when 4  { say-at($cv, $top + $r, $left + $c - 6 - text-width("4  $words"), 4, $words) }
        default { say-at($cv, $top + $r, $left + $c + 6, $part, $words) }
    }
}

#| A number in green and a name, at a place.
sub say-at(Canvas $cv, Int $r, Int $c, Int $number, Str $words) {
    $cv.put($r, $c, ~$number, 'green+bold');
    $cv.put($r, $c + 3, $words);
}

#| A number and a name, centred under the mark.
sub say-under-the-mark(Canvas $cv, Int $top, Str $said) {
    my $at = ($cv.cols - text-width($said)) div 2;
    say-at($cv, $top + mark-rows(MARK-LARGE) + 1, $at, 0, $said.substr(3));
}

# ------------------------------------------------------------ the beat

#| The whole mark, alone: the frame closed, the person now its heart, and
#| its corners lit brighter for one beat.
sub draw-whole(Canvas $cv, Int $ms) {
    my $beat = $ms < WELCOME-WHOLE + 300;
    my ($top, $left) = mark-origin($cv, MARK-LARGE);
    my $corner = $beat ?? 'bright+bold' !! 'green+bold';
    draw-mark($cv, $top, $left, MARK-LARGE, :style(-> $part { $part ~~ Int && $part > 0 ?? $corner !! 'bold' }));
}

# ------------------------------------------------------------ the brand

#| The rows the brand's words take under the mark, with a blank row above.
my constant BRAND-WORDS = 6;

#| The mark under the brand: iz4, what it is for, the person, and their
#| promises as the last check left them.
sub draw-brand(Canvas $cv, Greeting $g) {
    my $top  = (($cv.rows - mark-rows(MARK-SMALL) - BRAND-WORDS) div 2) max 0;    # the mark and its words, centred together
    my $left = ($cv.cols - MARK-SMALL) div 2;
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
