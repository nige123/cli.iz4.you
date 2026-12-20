# The welcome: iz4's mark comes together.  The mark is four people around
# a heart, each sitting at a corner with arms and legs held out.  A person
# sits at the top first, head, arms and legs: 0, humans first.  Do no
# harm sits at the right, human agency at the bottom, honesty at the left,
# a beat apart; then the heart between them, light green: 4, binding.  The
# four come in together until their feet touch, and the mark is whole:
# the heart turns green and beats once.  iz4 says what it is for and what
# the last check showed of the person's own promises, held long enough to
# read, and the home screen takes over.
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

#| Ready the welcome before its clock starts: the mark worked out.
sub ready-the-welcome() is export { ready-the-mark(MARK-SIZE) }

#| How long the welcome runs, in milliseconds, before home takes over.
sub welcome-length(--> Int) is export { less-motion() ?? WELCOME-STILL !! WELCOME-LAND }

#| Draw the welcome as it is at a moment, in milliseconds from its start.
sub draw-welcome(Canvas $cv, Int $ms, Greeting $g) is export {
    $cv.clear;
    return draw-brand($cv, $g)  if less-motion() || $ms >= WELCOME-BRAND;
    return draw-whole($cv, $ms) if $ms >= WELCOME-WHOLE;
    draw-coming-together($cv, $ms);
}

# ------------------------------------------------------------ coming together

#| Each person as they arrive, apart, then the heart; then all four coming
#| in together.  Each is named while they sit apart.
sub draw-coming-together(Canvas $cv, Int $ms) {
    my ($top, $left) = mark-origin($cv);
    my $apart = how-far-apart($ms);
    draw-heart($cv, $ms, $top, $left, $apart);
    draw-person($cv, $ms, $_, $top, $left, $apart) for 1..4;
}

#| The heart, once it has come: light green until the mark is whole, and
#| named under the mark while the four sit apart.
sub draw-heart(Canvas $cv, Int $ms, Int $top, Int $left, $apart) {
    return if $ms < WELCOME-HEART;
    draw-mark($cv, $top, $left, MARK-SIZE, :show([0]), :style({ 'pale' }));
    say-under-the-mark($cv, $top, 4) if $apart == 1;
}

#| One person, as much of them as has arrived, where they sit by now.
sub draw-person(Canvas $cv, Int $ms, Int $k, Int $top, Int $left, $apart) {
    my @parts = arrived-by($ms, $k);
    return unless @parts;
    my ($down, $across) = away-from-the-middle($k, $apart);
    draw-mark($cv, $top + $down, $left + $across, MARK-SIZE, :show(@parts));
    label($cv, $k, $top + $down, $left + $across) if $apart == 1;
}

#| The parts of a person there by now: the first comes head, arms and
#| legs, a moment apart; each of the others whole, a beat after the last.
sub arrived-by(Int $ms, Int $k --> List) {
    my $since = $ms - arrives($k);
    return () if $since < 0;
    return person($k) if $k > 1;
    person(1).head((1 + $since div WELCOME-PART) min 3).List;
}

#| When a person arrives, 1 to 4.
sub arrives(Int $k --> Int) {
    return WELCOME-FIRST if $k == 1;
    WELCOME-FIRST + 2 * WELCOME-PART + ($k - 1) * WELCOME-BEAT;
}

#| How far apart the four still sit, 1 to 0: apart until they come in
#| together, then closer, slowing as their feet meet.
sub how-far-apart(Int $ms) {
    my $t = (($ms - WELCOME-TOGETHER) / (WELCOME-WHOLE - WELCOME-TOGETHER) max 0) min 1;
    (1 - $t) ** 2;
}

#| Where a person sits while apart, in rows and columns from their place.
sub away-from-the-middle(Int $k, $apart --> List) {
    my ($rows, $cols) = (APART-ROWS * $apart).round, (APART-COLS * $apart).round;
    given $k {
        when 1  { (-$rows, 0) }      # do no harm, at the top
        when 2  { (0, $cols)  }      # human agency, at the right
        when 3  { ($rows, 0)  }      # honesty, at the bottom
        default { (0, -$cols) }      # binding, at the left
    }
}

#| A person named beside their head: their number in green, their name.
#| They are numbered from 0, humans first, at the top.
sub label(Canvas $cv, Int $k, Int $top, Int $left) {
    my $number = $k - 1;
    my $words  = FOUNDATION-WORDS[$number];
    my ($r, $c) = middle-of(MARK-SIZE, $k);
    given $k {
        when 4  { say-at($cv, $top + $r, $left + $c - 6 - text-width("$number  $words"), $number, $words) }
        default { say-at($cv, $top + $r, $left + $c + 6, $number, $words) }
    }
}

#| A number in green and a name, at a place.
sub say-at(Canvas $cv, Int $r, Int $c, Int $number, Str $words) {
    $cv.put($r, $c, ~$number, 'green+bold');
    $cv.put($r, $c + 3, $words);
}

#| A number and its name, centred under the mark and the people below it.
sub say-under-the-mark(Canvas $cv, Int $top, Int $number) {
    my $words = FOUNDATION-WORDS[$number];
    my $at = ($cv.cols - text-width("$number  $words")) div 2;
    say-at($cv, $top + mark-rows(MARK-SIZE) + APART-ROWS + 1, $at, $number, $words);
}

# ------------------------------------------------------------ the beat

#| The whole mark, the four together: its heart turns green, lit brighter
#| for one beat.
sub draw-whole(Canvas $cv, Int $ms) {
    my $beat  = $ms < WELCOME-WHOLE + 300;
    my $heart = $beat ?? 'bright+bold' !! 'green+bold';
    my ($top, $left) = mark-origin($cv);
    draw-mark($cv, $top, $left, MARK-SIZE, :style(-> $part { $part ~~ Int ?? $heart !! 'bold' }));
}

# ------------------------------------------------------------ the brand

#| The rows the brand's words take under the mark, with a blank row above.
my constant BRAND-WORDS = 6;

#| The mark under the brand: iz4, what it is for, the person, and their
#| promises as the last check left them.
sub draw-brand(Canvas $cv, Greeting $g) {
    my $top  = (($cv.rows - mark-rows(MARK-SIZE) - BRAND-WORDS) div 2) max 0;    # the mark and its words, centred together
    my $left = ($cv.cols - MARK-SIZE) div 2;
    draw-mark($cv, $top, $left, MARK-SIZE);
    my $r = $top + mark-rows(MARK-SIZE) + 1;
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

#| Where the mark's top left goes while it comes together: in the middle,
#| with room above and below for the people sitting apart, and for the
#| heart's name.
sub mark-origin(Canvas $cv --> List) {
    my $rows = mark-rows(MARK-SIZE) + 2 * APART-ROWS + 2;
    ((($cv.rows - $rows) div 2) max 0) + APART-ROWS, ($cv.cols - MARK-SIZE) div 2;
}
