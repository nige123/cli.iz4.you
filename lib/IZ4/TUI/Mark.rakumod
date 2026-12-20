# The iz4 mark, drawn in a terminal: a diamond frame with a small diamond
# at each of its four corners, and the code-like diamond at its heart.
# The five diamonds are the foundation's five invariants: the heart is
# humans-first, Invariant Zero; do-no-harm, human-agency, honesty and
# binding are the corners, top, right, bottom and left.  Before the heart
# there is a person, drawn where it will be: the welcome starts with them.
#
# The frame and the corners are drawn in whole cells, so their edges step
# two columns a row and come out straight and angular.  The heart and the
# person are finer, in half blocks.  A pixel is a column wide and half a
# row high, so the mark is square on a terminal; its shape is worked out
# from its geometry at any size, and only the heart's pattern is carried,
# as a grid taken from the brand's own drawing.
unit module IZ4::TUI::Mark;

use IZ4::TUI::Term;

# Its proportions.  Lines are two columns wide, so every distance that
# places one is a whole number of pixels: then each line falls exactly
# between two columns.
my constant CORNER-SIZE = 0.2;     # a corner diamond's reach, as a share of half the mark
my constant OPENING     = 0.1;     # the outer line's break either side of each side's middle, the same
my constant LINE        = 0.6;     # half a line's thickness: two columns wide on every slant
my constant INNER-LINE  = 3;       # pixels inside the outer line: one clear column between them
my constant HEART-GAP   = 2.5;     # pixels between the inner line and the heart

#| The heart's pattern: '#' is ink, across the diamond's square.
my constant HEART = (
    '.####..####..........#..........####..####.',
    '#.##..####..........###..........####..##.#',
    '##...####..........##.##..........####...##',
    '##..####..........##...##..........####..##',
    '#..####..........##..#..##..........####..#',
    '..####..........##..###..##..........####..',
    '.####...........##.#####.##...........####.',
    '####..........#..##.###.##.............####',
    '###..........##...##.#.##..#............###',
    '##............#.#..##.##...#.............##',
    '#............##.....###....#####..........#',
    '............####..#..#..####...#...........',
    '.........#.#.####..#...#..######.#.........',
    '.........#.####.##.#...#.####..#.##........',
    '.......###.#..#..###...#####.....#.........',
    '...............#..##...##.....####.........',
    '.....##...##....#.....##..#.######..##.....',
    '....####..#..##.##..#.#..##.###....####....',
    '...##..##...#.#.#..#.....##.#.#...##..##...',
    '..##..#.##..###.#.##....##...##..##.#..##..',
    '.##..###.##..####...#..##..###..##.###..##.',
    '##..#####.##..##...#####...##..##.#####..##',
    '.##..###.##..##..########.......##.###..##.',
    '..##..#.##....##.#.#.#..##.......##.#..##..',
    '...##..##..#.#.###.#.....##..#.#..##..##...',
    '....####...#.#.....##...#.####.....####....',
    '.....##..######....##.....#####.....##.....',
    '.........##......#..#######.##....#........',
    '.......###..###....#######.....##..........',
    '........#...###...###.##.#..##.####........',
    '..........#.#.#...##...###..#.##.#.........',
    '............###...#..#..##..#..#...........',
    '#............##...##...###..####..........#',
    '##..........##....###.####..###..........##',
    '###..........###...######...............###',
    '####..........#..#.#####.###...........####',
    '.####............#.####..###..........####.',
    '..####...........###.####............####..',
    '#..####............#....##..........####..#',
    '##..####...........................####..##',
    '##...####...........##.#..........####...##',
    '#.##..####..........##...........####..##.#',
    '.####..####..........#..........####..####.',
);

#| Every cell of the mark that holds anything, for one n pixels across,
#| worked out once a size: its row and column, the corner or frame line
#| that fills it whole, and the finer parts in its top and bottom halves.
#| A part is 0 for the heart, 1 to 4 for the corners, 'frame', or 'head',
#| 'arms' or 'legs' for the person.
my %cells-of-size;
sub cells-of(Int $n --> List) {
    %cells-of-size{$n} //= cells-worked-out($n);
    %cells-of-size{$n}<>;                               # the cells themselves, not the one item holding them
}

sub cells-worked-out(Int $n --> List) {
    my $half = $n / 2;
    my @cells;
    for (^mark-rows($n) X ^$n) -> ($row, $col) {
        my ($x, $y) = ($col + 0.5 - $half, 2 * $row + 1 - $half);    # the cell's middle, from the mark's
        my @in = line-at($half, $x, $y), fine-at($half, $x, $y - 0.5), fine-at($half, $x, $y + 0.5);
        @cells.push([$row, $col, |@in]) if @in.grep(*.defined);
    }
    @cells.List;
}

#| The corner or the frame line at a point, if one is there: whole cells.
#| The mark's measures for its size: how far a corner's reach is, how far
#| its middle sits from the mark's, and where the inner line and the heart
#| reach.  A corner's size is even and its middle one row in from the edge,
#| so its tips come to a point on a row of their own, inside the mark.
sub measures($half --> Map) {
    my $size  = 2 * (CORNER-SIZE * $half / 2).round;
    my $reach = $half - 1 - $size;
    my $inner = $reach - INNER-LINE;
    Map.new((:$size, :$reach, :$inner, :heart($inner - HEART-GAP)));
}

sub line-at($half, $x, $y) {
    my %m = measures($half);
    my ($reach, $size) = %m<reach size>;
    for corner-centres($reach).kv -> $k, ($cx, $cy) {
        my $d = abs($x - $cx) + abs($y - $cy);
        next if $d > $size + LINE;
        return $d >= $size - LINE ?? $k + 1 !! Nil;     # a hollow diamond
    }
    my $l1 = abs($x) + abs($y);
    return 'frame' if abs($l1 - %m<inner>) <= LINE;
    return Nil unless abs($l1 - $reach) <= LINE;
    is-on-the-outer-line(abs($y), $reach, $size, $half) ?? 'frame' !! Nil;
}

#| Whether the outer line is drawn on a row, |y| from the middle: it runs
#| from corner to corner with a break at the middle of each side.  It is
#| cut by whole rows, never between the two columns of a row, so its ends
#| come out square.
sub is-on-the-outer-line($y, $reach, $size, $half --> Bool) {
    my $clear = ($size + LINE) / 2;                     # the rows a corner already fills
    return False if $y >= $reach - $clear || $y <= $clear;
    abs($reach - 2 * $y) >= OPENING * $half;
}

#| The person or the heart at a point, in half blocks.  Where both are,
#| it is the person: the two are never shown together.
sub fine-at($half, $x, $y) {
    my $u = measures($half)<heart>;
    my ($px, $py) = ($x / $u, $y / $u);            # the heart's own measure: its diamond reaches 1
    my $person = person-at($px, $py);
    return $person if $person.defined;
    return Nil if abs($px) + abs($py) > 1;
    heart-at($px, $py) ?? 0 !! Nil;
}

#| The person, in straight lines: a diamond for a head over a body, arms
#| held straight out, and legs apart.  Measured as the heart is.
sub person-at($x, $y) {
    return 'head' if abs($x) + abs($y + 0.62) <= 0.24;
    return 'head' if abs($x) <= 0.12 && -0.4 <= $y <= 0.2;           # the body comes with the head
    return 'arms' if abs($y + 0.2) <= 0.06 && abs($x) <= 0.7;
    return 'legs' if 0.14 <= $y <= 0.9 && abs(abs($x) - ($y - 0.14) * 0.66) <= 0.08;
    Nil;
}

#| The four corners' middles, top, right, bottom and left.
sub corner-centres($reach --> List) {
    ((0, -$reach), ($reach, 0), (0, $reach), (-$reach, 0));
}

#| Whether the heart has ink at a point, each axis from -1 to 1.
sub heart-at($x, $y --> Bool) {
    my $size = HEART.elems;
    my $col = ((($x + 1) / 2 * $size).floor max 0) min $size - 1;
    my $row = ((($y + 1) / 2 * $size).floor max 0) min $size - 1;
    HEART[$row].substr($col, 1) eq '#';
}

#| The cell, in rows and columns from the mark's top left, at the middle
#| of one of its parts: 0 the heart, 1 to 4 the corners.
sub middle-of(Int $n, Int $part --> List) is export {
    my $half = $n / 2;
    my ($cx, $cy) = $part == 0 ?? (0, 0) !! corner-centres(measures($half)<reach>)[$part - 1];
    ((($cy + $half) / 2).floor, ($cx + $half).floor);
}

#| Draw the mark n pixels across with its top left at (row, col): only the
#| parts asked for, each in the style &style gives it.  The person is not
#| drawn unless asked for.
sub draw-mark(Canvas $cv, Int $row, Int $col, Int $n, :@show = (0, 1, 2, 3, 4, 'frame'), :&style = &mark-style) is export {
    my $wanted = @show.map(~*).Set;
    for cells-of($n) -> ($r, $c, $line, $top-part, $bottom-part) {
        my ($top, $bottom) = shown-in-a-cell($line, $top-part, $bottom-part, $wanted);
        next unless $top.defined || $bottom.defined;
        $cv.put($row + $r, $col + $c, half-block($top, $bottom), style($top // $bottom));
    }
}

#| What a cell shows of its parts: its line whole, if that is wanted;
#| else whichever of its finer parts are.
sub shown-in-a-cell($line, $top, $bottom, $wanted --> List) {
    return ($line, $line) if $line.defined && $wanted{~$line};
    ($top.defined && $wanted{~$top} ?? $top !! Nil, $bottom.defined && $wanted{~$bottom} ?? $bottom !! Nil);
}

#| The block that fills a cell's top half, its bottom half, or both.
sub half-block($top, $bottom --> Str) {
    $top.defined && $bottom.defined ?? '█' !! $top.defined ?? '▀' !! '▄';
}

#| Work out the mark at a size before it is first drawn, so that its first
#| frame comes as quickly as the rest.
sub ready-the-mark(Int $n) is export { cells-of($n); }

#| How many rows the mark takes, n pixels across.
sub mark-rows(Int $n --> Int) is export { ($n + 1) div 2 }

#| The mark's own colours: the four corners green, the rest the ink of the
#| words, bold.
sub mark-style($part --> Str) is export { $part ~~ Int && $part > 0 ?? 'green+bold' !! 'bold' }
