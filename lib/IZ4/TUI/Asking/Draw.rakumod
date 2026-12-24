# Copyright Nige Ltd. Author: Nigel Hamilton.
# A new promise, drawn while the coach asks for it: the card's three
# parts and how far the asking has come, what was said so far, the one
# question, and the line the person types their answer on.
unit module IZ4::TUI::Asking::Draw;

use IZ4::TUI::Term;
use IZ4::TUI::Draw;
use IZ4::TUI::Asking::Conversation;
use IZ4::TUI::Asking::Words;
use IZ4::Words;

constant ANSWER-BOX-ROWS = 1;

#| Draw the asking as it is now.
sub draw-asking(Canvas $cv, Conversation $talk) is export {
    $cv.clear;
    my $bottom  = $cv.rows - 1;
    my $box-top = $bottom - ANSWER-BOX-ROWS - 2;
    draw-asking-title($cv, $talk);
    rule-across($cv, 1);
    draw-stages($cv, $talk, 2);
    rule-across($cv, 5);
    my @question = lines-of-width($talk.question || phrase('tui-asking.thinking'), $cv.cols - 2).head(3);
    draw-told($cv, $talk, 7, $box-top - 2 - @question);
    $cv.put($box-top - @question + .key, 1, .value, 'bold') for @question.pairs;
    draw-answer-box($cv, $talk, $box-top);
    $cv.centre($bottom, phrase('tui-asking.keys-asking'), 'dim');
}

sub draw-asking-title(Canvas $cv, Conversation $talk) {
    my $c = $cv.put(0, 0, '◈', 'green+bold');
    $c = $cv.put(0, $c, ' iz4  ', 'bold');
    $cv.put(0, $c, $talk.domain ~ ' · ' ~ phrase('tui-asking.a-new-promise'));
    my $where = phrase('tui-asking.stage-of-n', k => stage-number($talk.stage), n => +stages());
    $cv.put(0, $cv.cols - text-width($where), $where, 'dim');
}

#| 1, 2 or 3: which part of the card the asking is on.  Naming it and
#| saying yes to it come after the third.
sub stage-number(Str $stage --> Int) {
    my $at = stages().first(*[0] eq $stage, :k);
    $at.defined ?? $at + 1 !! +stages();
}

#| The card's parts, a row each: done, being asked, or still to come.
sub draw-stages(Canvas $cv, Conversation $talk, Int $top) {
    my $now = stage-number($talk.stage);
    for stages().kv -> $k, ($stage, $label, $about) {
        my ($mark, $style, $words) = do given $k + 1 <=> $now {
            when Less { ('✓', 'green', $talk.words-for($stage) || $about) }
            when Same { ('●', 'green', $about) }
            default   { ('○', 'dim',   '') }
        };
        $cv.put($top + $k, 1,  $label, 'dim');
        $cv.put($top + $k, 11, $mark, $style);
        $cv.put($top + $k, 13, fit($words, $cv.cols - 14), $k + 1 == $now ?? 'bold' !! '');
    }
}

#| What was said so far, the newest at the bottom: the coach's lines as
#| it said them, the person's own after a ›.
sub draw-told(Canvas $cv, Conversation $talk, Int $top, Int $last) {
    my $room = ($last - $top + 1) max 1;
    my @rows = $talk.told.map(-> ($who, $line) {
        |lines-of-width($line, $cv.cols - 6).map({ [$who, $_] })
    }).tail($room);
    for @rows.kv -> $k, ($who, $line) {
        $who eq 'you'
            ?? $cv.put($top + $k, 3, '› ' ~ $line, 'bold')
            !! $cv.put($top + $k, 3, $line, 'dim');
    }
}

#| The line the answer is typed on, in a box named for the part being asked.
sub draw-answer-box(Canvas $cv, Conversation $talk, Int $top) {
    my $title = ' ' ~ (stages().first(*[0] eq $talk.stage) // ['', $talk.stage.uc])[1] ~ ' ';
    my $inner = $cv.cols - 2;
    $cv.put($top, 0, '┏━' ~ $title ~ '━' x ($inner - 1 - text-width($title)) ~ '┓', 'green');
    $cv.put($top + 1, 0, '┃', 'green');
    $cv.put($top + 1, $cv.cols - 1, '┃', 'green');
    $cv.put($top + 2, 0, '┗' ~ '━' x $inner ~ '┛', 'green');
    return unless $talk.waits-for-the-person;
    $cv.put($top + 1, 2, '❯', 'green+bold');
    $cv.put($top + 1, 4, the-end-of($talk.typed, $cv.cols - 8) ~ '▌', 'bold');
}

#| The end of what is typed, so the person always sees where they are.
sub the-end-of(Str $text, Int $w --> Str) {
    return $text if text-width($text) <= $w;
    '…' ~ $text.substr(* - ($w - 1));
}
