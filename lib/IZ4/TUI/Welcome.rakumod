# The welcome: iz4's mark, and the foundation it stands for.  The mark is
# four people around a heart, each sitting at a corner with arms and legs
# held out.  It is there from the start, grey.  Then each part is lit
# green as its invariant is named under it: the person at the top, 0,
# humans first; do no harm at the right, human agency at the bottom,
# honesty at the left; and the heart, 4, binding, which holds them.  With
# all five lit, the whole mark beats once.  iz4 says what it is for and
# what the last check showed of the person's own promises, held long
# enough to read, and the home screen takes over.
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

#| Ready the welcome before its clock starts: the mark worked out, at
#| both its sizes.
sub ready-the-welcome() is export { ready-the-mark($_) for MARK-SIZE, BRAND-MARK-SIZE }

#| How long the welcome runs, in milliseconds, before home takes over.
sub welcome-length(--> Int) is export { less-motion() ?? WELCOME-STILL !! WELCOME-LAND }

#| Draw the welcome as it is at a moment, in milliseconds from its start.
sub draw-welcome(Canvas $cv, Int $ms, Greeting $g) is export {
    $cv.clear;
    return draw-brand($cv, $g)        if less-motion() || $ms >= WELCOME-BRAND;
    return                            if $ms < WELCOME-SHOWN;
    return draw-all-green($cv, $ms)   if $ms >= WELCOME-GREEN;
    draw-naming($cv, being-named($ms));
}

# ------------------------------------------------------------ naming

#| The mark, grey, with each invariant named so far lit green, and the
#| one being named now said under it.
sub draw-naming(Canvas $cv, Int $now) {
    my ($top, $left) = mark-origin($cv);
    draw-mark($cv, $top, $left, MARK-SIZE, :style(-> $part { lit-or-not(invariant-of($part), $now) }));
    say-under-the-mark($cv, $top, $now) if $now >= 0;
}

#| Which invariant is being named at a moment, 0 to 4; -1 before the first.
sub being-named(Int $ms --> Int) {
    return -1 if $ms < WELCOME-NAMED;
    (($ms - WELCOME-NAMED) div WELCOME-BEAT) min 4;
}

#| How a part of the mark looks: brighter while its invariant is named,
#| green once it has been, grey until then.
sub lit-or-not(Int $invariant, Int $now --> Str) {
    return 'bright+bold' if $invariant == $now;
    return 'green'       if $invariant < $now;
    'dim';
}

#| An invariant's number in green and its name, centred under the mark.
sub say-under-the-mark(Canvas $cv, Int $top, Int $number) {
    my $words = FOUNDATION-WORDS[$number];
    my $c = ($cv.cols - text-width("$number  $words")) div 2;
    my $r = $top + mark-rows(MARK-SIZE) + 1;
    $cv.put($r, $c, ~$number, 'green+bold');
    $cv.put($r, $c + 3, $words);
}

# ------------------------------------------------------------ the beat

#| The whole mark green, all five named: lit brighter for one beat.
sub draw-all-green(Canvas $cv, Int $ms) {
    my $style = $ms < WELCOME-GREEN + 300 ?? 'bright+bold' !! 'green+bold';
    my ($top, $left) = mark-origin($cv);
    draw-mark($cv, $top, $left, MARK-SIZE, :style({ $style }));
}

# ------------------------------------------------------------ the brand

#| The rows the brand's words take under the mark, with a blank row above.
my constant BRAND-WORDS = 6;

#| The mark under the brand: iz4, what it is for, the person, and their
#| promises as the last check left them.
sub draw-brand(Canvas $cv, Greeting $g) {
    my $top  = (($cv.rows - mark-rows(BRAND-MARK-SIZE) - BRAND-WORDS) div 2) max 0;    # the mark and its words, centred together
    my $left = ($cv.cols - BRAND-MARK-SIZE) div 2;
    draw-mark($cv, $top, $left, BRAND-MARK-SIZE);
    my $r = $top + mark-rows(BRAND-MARK-SIZE) + 1;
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

#| Where the mark's top left goes while the foundation is named: in the
#| middle, with a row under it for each invariant's name.
sub mark-origin(Canvas $cv --> List) {
    my $rows = mark-rows(MARK-SIZE) + 2;
    (($cv.rows - $rows) div 2) max 0, ($cv.cols - MARK-SIZE) div 2;
}
