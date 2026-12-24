# Copyright Nige Ltd. Author: Nigel Hamilton.
# A change of intent, drawn while a person reads it: the title, how much
# there is to read and how far they are, the one item in front of them in
# approve's own words, its question, and the choices.  At the end the
# confirm comes over the screen: the one step that cannot be taken back.
unit module IZ4::TUI::Change::Draw;

use IZ4::Settings;
use IZ4::TUI::Term;
use IZ4::TUI::Draw;
use IZ4::TUI::Choices;
use IZ4::TUI::Words;
use IZ4::TUI::Change::Walk;
use IZ4::TUI::Change::Words;
use IZ4::Words;

constant WALK-BOX-ROWS = 4;      # the walk's choices: 0 to 3
constant CONFIRM-WIDTH = 56;

#| Draw the walk as it is at a moment (seconds).
sub draw-walk(Canvas $cv, ChangeWalk $walk, $now = now.Num) is export {
    $cv.clear;
    my $bottom  = $cv.rows - 1;
    my $box-top = $bottom - WALK-BOX-ROWS - 2;
    draw-walk-title($cv, $walk);
    rule-across($cv, 1);
    $cv.put(2, 1, fit(alters-n($walk.count), $cv.cols - 2));
    draw-progress($cv, $walk, 3);
    rule-across($cv, 4);
    draw-item($cv, $walk.lines, 5, $box-top - 3);
    draw-walk-feedback($cv, $walk, $box-top - 2, $now);
    $cv.put($box-top - 1, 1, fit($walk.item<question> // '', $cv.cols - 2), 'bold');
    draw-choice-box($cv, $box-top, phrase('tui-change.n-of', k => $walk.at + 1, n => $walk.count), walk-choices(), $walk.choice, :rows(WALK-BOX-ROWS));
    $cv.centre($bottom, phrase('tui-change.keys-walk'), 'dim');
    draw-confirm($cv, $walk) if $walk.confirming;
}

sub draw-walk-title(Canvas $cv, ChangeWalk $walk) {
    my $c = $cv.put(0, 0, '◈', 'green+bold');
    $c = $cv.put(0, $c, ' iz4  ', 'bold');
    $cv.put(0, $c, $walk.domain ~ ' · ' ~ phrase('tui-change.this-change'));
    $cv.put(0, $cv.cols - text-width(phrase('tui-change.waits-on-your-yes')), phrase('tui-change.waits-on-your-yes'), 'amber');
}

#| A dot for each item: filled for those read so far and the one in front
#| of the person, open for those still to come.
sub draw-progress(Canvas $cv, ChangeWalk $walk, Int $r) {
    my $c = 1;
    for ^$walk.count -> $k {
        my $read = $k <= $walk.at || $walk.confirming;
        $c = $cv.put($r, $c, ($read ?? '●' !! '○') ~ ' ', $read ?? 'green' !! 'dim');
    }
    my $where = phrase('tui-change.n-of', k => $walk.at + 1, n => $walk.count);
    $cv.put($r, $cv.cols - 1 - text-width($where), $where, 'dim');
}

#| The item's lines between two rows, the first in bold, a line taken out
#| in red and one put in in green.  A long line wraps under itself; what
#| does not fit says how to see it all.
sub draw-item(Canvas $cv, @given, Int $top, Int $last) {
    my @lines = @given.map({ |wrapped($_, $cv.cols - 2) });
    my $room  = ($last - $top + 1) max 1;
    my @shown = @lines > $room ?? (|@lines.head($room - 1), n-more-lines(@lines - $room + 1)) !! @lines;
    for @shown.kv -> $k, $line {
        $cv.put($top + $k, 1, fit($line, $cv.cols - 2), line-style($line, :first($k == 0)));
    }
}

#| A line cut to a width, its later parts set in under where its words begin.
sub wrapped(Str $line, Int $w --> List) {
    return ($line,) if text-width($line) <= $w;
    my $indent = ' ' x ($line.chars - $line.trim-leading.chars + 2);
    my @parts  = lines-of-width($line.trim-leading, $w - $indent.chars);
    ($line.substr(0, $line.chars - $line.trim-leading.chars) ~ @parts.head, |@parts.skip.map({ $indent ~ $_ })).List;
}

sub line-style(Str $line, Bool :$first --> Str) {
    return 'bold' if $first;
    given $line.trim {
        when .starts-with('+') { 'green' }
        when .starts-with('-') { 'red' }
        when .starts-with('...') { 'dim' }
        default { '' }
    }
}

sub draw-walk-feedback(Canvas $cv, ChangeWalk $walk, Int $r, $now) {
    return unless $walk.flash;
    return unless $now - $walk.flash-at < TUI-FLASH-SECS;
    $cv.put($r, 1, fit($walk.flash, $cv.cols - 2), 'amber');
}

# ------------------------------------------------------------ the confirm

#| The confirm, over the faded walk: what is signed, with what, and the
#| only two keys that do anything.
sub draw-confirm(Canvas $cv, ChangeWalk $walk) {
    $cv.fade($_) for ^($cv.rows - 1);
    my @rows = confirm-rows($walk);
    my $top  = (($cv.rows - @rows - 3) div 2) max 0;
    my $left = ($cv.cols - CONFIRM-WIDTH) div 2;
    my $edge = '━' x ((CONFIRM-WIDTH - 2 - text-width(" {CONFIRM} ")) div 2);
    my $head = '┏' ~ $edge ~ " {CONFIRM} " ~ $edge;
    $cv.put($top, $left, $head ~ '━' x (CONFIRM-WIDTH - 1 - text-width($head)) ~ '┓', 'green');
    for @rows.kv -> $k, ($text, $style) {
        $cv.put($top + 1 + $k, $left, '┃' ~ ' ' x (CONFIRM-WIDTH - 2) ~ '┃', 'green');
        $cv.put($top + 1 + $k, $left + 3, fit($text, CONFIRM-WIDTH - 6), $style);
    }
    $cv.put($top + 1 + @rows, $left, '┗' ~ '━' x (CONFIRM-WIDTH - 2) ~ '┛', 'green');
    $cv.put($cv.rows - 1, 0, ' ' x $cv.cols);                  # the walk's keys give way to the confirm's
    $cv.centre($cv.rows - 1, phrase('tui-change.keys-confirm'), 'dim');
}

#| The confirm's rows: [text, style] each.
sub confirm-rows(ChangeWalk $walk --> List) {
    my @signer = $walk.signer ?? signed-with($walk.key-words) !! unsigned-here();
    my $keys   = ' ' x ((CONFIRM-WIDTH - 6 - text-width(phrase('tui-change.enter-signs-esc-not-yet'))) div 2) ~ phrase('tui-change.enter-signs-esc-not-yet');
    (['', ''],
     [sign-your-yes-to($walk.count), 'bold'],
     ['', ''],
     |$walk.summaries.head(5).map({ ['✓ ' ~ $_, 'green'] }),
     ['', ''],
     |@signer.map({ [$_, ''] }),
     ['', ''],
     [$keys, 'bold'],
    ).List;
}
