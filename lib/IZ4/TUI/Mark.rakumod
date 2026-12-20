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
# It is drawn in quadrant blocks: four pixels a cell, two across and two
# down, each half a column wide and half a row high.  Its shape is worked
# out from the brand's own geometry, at any size; the heart is a plain
# diamond, the same on every side.  Distances are measured in column
# widths, and a row is two of them high, so the mark is square on a
# terminal.
unit module IZ4::TUI::Mark;

use IZ4::TUI::Term;

# The brand's own proportions, each a share of the reach from the mark's
# middle to the tip of a head, as measured on its drawing.
my constant HEAD-MIDDLE = 0.825;    # how far a head's middle sits from the mark's
my constant HEAD-OUTER  = 0.175;    # a head's reach
my constant HEAD-INNER  = 0.08;     # the reach of the space inside a head
my constant LEGS        = 0.822;    # where the legs run
my constant ARMS        = 0.688;    # where the arms run
my constant LINE        = 0.093;    # how thick an arm or a leg is
my constant FEET        = 0.03;     # half the gap where two people's feet meet
my constant HEART-REACH = 0.4;      # the heart's reach

#| The parts of one of the four people, 1 to 4.
sub person(Int $k --> List) is export { "head-$k", "arms-$k", "legs-$k" }

#| Every part of the mark: the heart, and the four people.
sub the-whole-mark(--> List) is export { (0, |(1..4).map({ |person($_) })) }

#| Every cell of the mark that holds anything, for one n columns wide,
#| worked out once a size: its row and column, then the part at each of
#| its four pixels, top left, top right, bottom left, bottom right.  A part
#| is 0 for the heart, or a person's head, arms or legs ('legs-2').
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
        my @in = pixels-of($row, $col, $half).map(-> ($x, $y) { part-at($reach, $x, $y) });
        @cells.push([$row, $col, |@in]) if @in.grep(*.defined);
    }
    @cells.List;
}

#| The middles of a cell's four pixels, from the mark's middle.
sub pixels-of(Int $row, Int $col, $half --> List) {
    my ($left, $top) = ($col - $half, 2 * $row - $half);
    (($left + 0.25, $top + 0.5), ($left + 0.75, $top + 0.5),       # top left, top right
     ($left + 0.25, $top + 1.5), ($left + 0.75, $top + 1.5));      # bottom left, bottom right
}

#| The part of the mark at a point, if any: a person's, else the heart's.
sub part-at($reach, $x, $y) { person-at($reach, $x, $y) // heart-or-not($reach, $x, $y) }

#| The part of a person at a point.  Each person's arms and legs reach
#| halfway along each side, to meet their neighbours'.
sub person-at($reach, $x, $y) {
    for heads($reach).kv -> $k, ($cx, $cy) {
        my $d = (abs($x - $cx) + abs($y - $cy)) / $reach;
        next if $d > HEAD-OUTER;
        return $d >= HEAD-INNER ?? "head-{$k + 1}" !! Nil;     # a hollow diamond
    }
    my $l1 = (abs($x) + abs($y)) / $reach;
    return "arms-{whose($x, $y)}" if abs($l1 - ARMS) <= LINE / 2;
    return Nil unless abs($l1 - LEGS) <= LINE / 2;
    return Nil if abs(abs($x) - abs($y)) / $reach < FEET;      # where two people's feet meet
    "legs-{whose($x, $y)}";
}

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

#| The cell, in rows and columns from the mark's top left, at the middle
#| of the heart (0) or of a person's head (1 to 4).
sub middle-of(Int $n, Int $part --> List) is export {
    my $half = $n / 2;
    my ($cx, $cy) = $part == 0 ?? (0, 0) !! heads($half - 0.3)[$part - 1];
    ((($cy + $half) / 2).floor, ($cx + $half).floor);
}

#| Draw the mark n columns wide with its top left at (row, col): only the
#| parts asked for, each in the style &style gives it.
sub draw-mark(Canvas $cv, Int $row, Int $col, Int $n, :@show = the-whole-mark(), :&style = &mark-style) is export {
    my $wanted = @show.map(~*).Set;
    for cells-of($n) -> ($r, $c, *@parts) {
        my @shown = @parts.map({ $_.defined && $wanted{~$_} ?? $_ !! Nil });
        my $first = @shown.first(*.defined);
        next without $first;
        $cv.put($row + $r, $col + $c, quadrant-block(@shown), style($first));
    }
}

#| The block whose four quarters are those shown: top left, top right,
#| bottom left, bottom right.
my constant QUADRANTS = (' ', '▘', '▝', '▀', '▖', '▌', '▞', '▛', '▗', '▚', '▐', '▜', '▄', '▙', '▟', '█');
sub quadrant-block(@shown --> Str) {
    QUADRANTS[[+] @shown.kv.map(-> $i, $part { $part.defined ?? 2 ** $i !! 0 })];
}

#| Work out the mark at a size before it is first drawn, so that its first
#| frame comes as quickly as the rest.
sub ready-the-mark(Int $n) is export { cells-of($n); }

#| How many rows the mark takes, n columns wide.
sub mark-rows(Int $n --> Int) is export { ($n + 1) div 2 }

#| The mark's own colours: the heart green, the four people the ink of the
#| words, bold.
sub mark-style($part --> Str) is export { $part ~~ Int ?? 'green+bold' !! 'bold' }
