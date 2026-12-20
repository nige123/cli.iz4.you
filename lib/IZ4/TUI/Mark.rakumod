# The iz4 mark, drawn in a terminal: a diamond frame with a small diamond
# at each of its four corners, and the code-like diamond at its heart.
# The five diamonds are the foundation's five invariants: the heart is
# humans-first, Invariant Zero; do-no-harm, human-agency, honesty and
# binding are the corners, top, right, bottom and left.
#
# It is drawn in half blocks, one column a pixel and two pixels a row, so
# the pixels come out square.  Its shape is worked out from its geometry
# at any size; only the heart's pattern is carried, as a grid taken from
# the brand's own drawing.
unit module IZ4::TUI::Mark;

use IZ4::TUI::Term;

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

#| The part of the mark at pixel (i, j) of one n pixels across: 0 for the
#| heart, 1 to 4 for the corners, 'frame', or Nil for empty.
sub part-at(Int $n, Int $i, Int $j) is export {
    my $half = $n / 2;
    my ($dx, $dy) = ($i + 0.5 - $half, $j + 0.5 - $half);
    my $reach = 0.84 * $half;                         # the corners' centres, from the middle
    for corner-centres($reach).kv -> $k, ($cx, $cy) {
        my $d = abs($dx - $cx) + abs($dy - $cy);
        next unless $d <= 0.17 * $half + 0.5;
        return $d >= 0.17 * $half - 1.1 ?? $k + 1 !! Nil;   # a hollow diamond
    }
    my $l1 = abs($dx) + abs($dy);
    return 'frame' if abs($l1 - $reach) <= 0.55 && abs(abs($dx) - abs($dy)) >= 0.2 * $half;   # the outer line, open mid-side
    return 'frame' if abs($l1 - 0.7 * $half) <= 0.6;                                          # the inner line
    return Nil unless $l1 <= 0.44 * $half;
    heart-at($dx / (0.44 * $half), $dy / (0.44 * $half)) ?? 0 !! Nil;
}

#| The four corners' centres, top, right, bottom and left.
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
    my ($cx, $cy) = $part == 0 ?? (0, 0) !! corner-centres(0.84 * $half)[$part - 1];
    ((($cy + $half) / 2).floor, ($cx + $half).floor);
}

#| Draw the mark n pixels across with its top left at (row, col): only the
#| parts asked for, each in the style &style gives it.
sub draw-mark(Canvas $cv, Int $row, Int $col, Int $n, :@show = (0, 1, 2, 3, 4, 'frame'), :&style = &mark-style) is export {
    draw-mark-row($cv, $row + $_ div 2, $col, $n, $_, @show, &style) for 0, 2 ...^ $n;
}

#| One row of the mark: two rows of pixels, as half blocks.
sub draw-mark-row(Canvas $cv, Int $r, Int $col, Int $n, Int $j, @show, &style) {
    for ^$n -> $i {
        my $top    = shown(part-at($n, $i, $j), @show);
        my $bottom = shown(part-at($n, $i, $j + 1), @show);
        next unless $top.defined || $bottom.defined;
        my $glyph = $top.defined && $bottom.defined ?? '█' !! $top.defined ?? '▀' !! '▄';
        $cv.put($r, $col + $i, $glyph, style($top // $bottom));
    }
}

#| How many rows the mark takes, n pixels across.
sub mark-rows(Int $n --> Int) is export { ($n + 1) div 2 }

my sub shown($part, @show) { $part.defined && @show.grep({ $_ eqv $part }) ?? $part !! Nil }

#| The mark's own colours: the four corners green, the rest the ink of the
#| words, bold.
sub mark-style($part --> Str) is export { $part ~~ Int && $part > 0 ?? 'green+bold' !! 'bold' }
