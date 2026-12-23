# Copyright Nige Ltd. Author: Nigel Hamilton.
# The iz4 mark, drawn in a terminal.  It is four people around a green
# heart.  Each sits at a corner: the small diamond is their head, the
# inner line their arms held out, the outer line their legs held out.
# Their hands meet their neighbours', and the mark is whole when their
# feet touch at the middle of each side.  They are the foundation: the
# person at the top is humans-first, Invariant Zero; do-no-harm sits at the
# right, human-agency at the bottom, honesty at the left; and the heart
# between them is binding, which holds them together.
#
# Here the people are numbered by their place, 1 to 4 from the top round
# to the left, and the heart is 0.
#
# Each cell is one pixel, drawn as the brand's own diamond.  The shape is
# worked out from the brand's geometry, at any size; the heart is a plain
# diamond, the same on every side.  Distances are measured in column
# widths, and a row is two of them high, so the mark is square on a
# terminal.
unit module IZ4::TUI::Mark;

use IZ4::TUI::Term;

# The brand's own proportions, each a share of the reach from the mark's
# middle to the tip of a head, as measured on its drawing.
my constant HEAD-MIDDLE = 0.825;    # how far a head's middle sits from the mark's
my constant HEAD-OUTER  = 0.175;    # a head's reach
my constant LEGS        = 0.822;    # where the legs run
my constant ARMS        = 0.688;    # where the arms run
my constant LINE-CELLS  = 2;        # how thick an arm, a leg or a head's line is, in cells: the same at any size, so lines stay clean
my constant FEET-CELLS  = 2;        # the gap where two people's feet meet, in cells either side of the middle of a side
my constant HEART-REACH = 0.4;      # the heart's reach

#| What each cell of the mark is drawn with: the brand's own diamond.
my constant MARK-PIXEL = '◆';

#| Which invariant of the foundation a part of the mark stands for, 0 to
#| 4: the person at the top is 0, humans first; then round to the right,
#| the bottom and the left; the heart is 4, binding, which holds them.
sub invariant-of($part --> Int) is export {
    return 4 if $part ~~ Int;
    $part.substr(*-1).Int - 1;
}

#| Every cell of the mark that holds anything, for one n columns wide,
#| worked out once a size: its row, its column and the part there.  Each
#| cell is one pixel, drawn as a diamond; a cell is twice as tall as it is
#| wide, so a row is two columns' worth of the mark.  A part is 0 for the
#| heart, or a person's head, arms or legs ('legs-2').
my %cells-of-size;
sub cells-of(Int $n --> List) {
    %cells-of-size{$n} //= cells-worked-out($n);
    %cells-of-size{$n}<>;                               # the cells themselves, not the one item holding them
}

sub cells-worked-out(Int $n --> List) {
    my $half  = $n / 2;
    my $reach = $half - 0.3;                            # to a head's tip, just inside the mark's edge
    my @cells;
    for (^mark-rows($n) X ^$n) -> ($row, $col) {
        my $part = part-at($reach, $col - $half + 0.5, 2 * $row - $half + 1);     # at the cell's middle
        @cells.push(($row, $col, $part)) if $part.defined;
    }
    @cells.List;
}

#| The part of the mark at a point, if any: a person's, else the heart's.
sub part-at($reach, $x, $y) { person-at($reach, $x, $y) // heart-or-not($reach, $x, $y) }

#| The part of a person at a point.  Each person's arms and legs reach
#| halfway along each side, to meet their neighbours'.
sub person-at($reach, $x, $y) {
    for heads($reach).kv -> $k, ($cx, $cy) {
        my $d = (abs($x - $cx) + abs($y - $cy)) / $reach;
        next if $d > HEAD-OUTER;
        return on-a-line($d * $reach, HEAD-OUTER * $reach - LINE-CELLS / 2) ?? "head-{$k + 1}" !! Nil;     # a hollow diamond
    }
    my $from-the-middle = abs($x) + abs($y);
    return "arms-{whose($x, $y)}" if on-a-line($from-the-middle, ARMS * $reach);
    return Nil unless on-a-line($from-the-middle, LEGS * $reach);
    return Nil if abs(abs($x) - abs($y)) < FEET-CELLS;           # where two people's feet meet
    "legs-{whose($x, $y)}";
}

#| Whether a point's distance from a middle lies on a line drawn at a
#| distance: within half a line's width of it.
sub on-a-line($distance, $at --> Bool) { abs($distance - $at) < LINE-CELLS / 2 }

#| Whose arm or leg a point is, 1 to 4: nearer the top or bottom, it is
#| that person's; nearer a side, the left or right person's.
sub whose($x, $y --> Int) {
    return $y < 0 ?? 1 !! 3 if abs($y) > abs($x);
    $x > 0 ?? 2 !! 4;
}

#| The heart at a point: 0 inside its diamond.
sub heart-or-not($reach, $x, $y) {
    abs($x) + abs($y) <= HEART-REACH * $reach ?? 0 !! Nil;
}

#| The four heads' middles, top, right, bottom and left.
sub heads($reach --> List) {
    my $m = HEAD-MIDDLE * $reach;
    ((0, -$m), ($m, 0), (0, $m), (-$m, 0));
}

#| Draw the mark n columns wide with its top left at (row, col), one
#| diamond a cell, each in the style &style gives its part.
sub draw-mark(Canvas $cv, Int $row, Int $col, Int $n, :&style = &mark-style) is export {
    for cells-of($n) -> ($r, $c, $part) {
        $cv.put($row + $r, $col + $c, MARK-PIXEL, style($part));
    }
}

#| Work out the mark at a size before it is first drawn, so that its first
#| frame comes as quickly as the rest.
sub ready-the-mark(Int $n) is export { cells-of($n); }

#| How many rows the mark takes, n columns wide.
sub mark-rows(Int $n --> Int) is export { ($n + 1) div 2 }

#| The mark's own colour: green, every part of it.
sub mark-style($part --> Str) is export { 'green+bold' }
