# Copyright Nige Ltd. Author: Nigel Hamilton.
# The home screen, drawn.  From the top: the title, the foundation, the
# promises with the lens on one, that promise's card, one line of
# feedback, the choices 0 to 4, and the keys.  Fixed rows, so nothing
# jumps; a taller window gives the list more rows.  A frame is a pure
# function of the Home and the time, so a test draws any state it likes.
unit module IZ4::TUI::Draw;

use IZ4::Settings;
use IZ4::TUI::Term;
use IZ4::TUI::Home;
use IZ4::TUI::Choices;
use IZ4::TUI::Words;
use IZ4::TUI::Change::Words;
use IZ4::Words;

#| The mark before a promise, and its style, by what its last run showed.
my constant MARK-LOOK = %(
    held     => ('◆', 'green'),
    broken   => ('✕', 'red+bold'),
    unknown  => ('?', 'amber'),
    promised => ('◇', 'dim'),
);

#| The result at the end of a promise's row.
my constant RESULT-LOOK = %(
    held     => ('✓', 'green'),
    broken   => ('✗', 'red+bold'),
    unknown  => ('?', 'amber'),
    promised => ('·', 'dim'),
);

constant BOX-ROWS = 7;        # the choices: a title edge, five rows, a foot

#| Draw the home screen onto a canvas, as it is at a moment (seconds).
sub draw-home(Canvas $cv, Home $home, $now = now.Num) is export {
    $cv.clear;
    my $bottom = $cv.rows - 1;
    draw-title($cv, $home);
    rule($cv, 1);
    draw-foundation($cv, $home, 2);
    rule($cv, 3);

    my $box-top   = $bottom - BOX-ROWS;
    my $feedback  = $box-top - 1;
    my @card      = $home.demo ?? feed-lines($home, $cv.cols) !! card-lines($home, $cv.cols);
    my $card-top  = $feedback - 1 - @card.elems;
    draw-list($cv, $home, 4, $card-top - 2);
    rule($cv, $card-top - 1);
    draw-card($cv, @card, $card-top);
    draw-feedback($cv, $home, $feedback, $now);
    draw-choices($cv, $home, $box-top);
    draw-keys($cv, $home, $bottom);
    draw-keys-explained($cv) if $home.mode eq 'keys';
}

sub rule(Canvas $cv, Int $r) { $cv.put($r, 0, '─' x $cv.cols, 'rule') }

# ------------------------------------------------------------ the top

sub draw-title(Canvas $cv, Home $home) {
    my $c = $cv.put(0, 0, '◈', 'green+bold');
    $c = $cv.put(0, $c, $home.demo ?? ' iz4 demo  ' !! ' iz4  ', 'bold');
    $cv.put(0, $c, $home.domain ~ ' · ' ~ $home.stage);
    my ($right, $style) = what-waits($home);
    $cv.put(0, $cv.cols - text-width($right), $right, $style);
}

#| The title's right side: what waits on the person, if anything.
sub what-waits(Home $home --> List) {
    return (phrase('tui.demo-notice'), 'dim')                     if $home.demo;
    return (n-broken($home.count('broken')), 'red') if $home.count('broken');
    return (phrase('tui-change.waits-on-your-yes'), 'amber')              if $home.change eq 'waits';
    return (phrase('tui-change.signed-ready'), 'green')                   if $home.change eq 'signed';
    my $unchecked = $home.count('promised') + $home.count('unknown');
    return (n-unchecked($unchecked), 'amber') if $unchecked;
    return (phrase('tui.none-of-its-own-yet'), 'dim') unless $home.promises;
    (phrase('tui.nothing-waits-now'), 'dim');
}

sub draw-foundation(Canvas $cv, Home $home, Int $r) {
    $cv.put($r, 1, 'foundation', 'dim');
    if $home.foundation-intact {
        $cv.put($r, 14, '◆ ', 'green');
        $cv.put($r, 16, phrase('tui.foundation-word-for-word'));
        $cv.put($r, $cv.cols - 7, '5 of 5', 'dim');
        return;
    }
    $cv.put($r, 14, '✕ ', 'red+bold');
    $cv.put($r, 16, fit(phrase('tui.foundation-altered'), $cv.cols - 17));
}

# ------------------------------------------------------------ the promises

#| The promises, one a row, between two rows of the screen.  The list
#| scrolls so the lens is always in sight.
sub draw-list(Canvas $cv, Home $home, Int $top, Int $last) {
    my $height = ($last - $top + 1) max 1;
    my $first  = (($home.lens - $height + 1) max 0);
    for ^$height -> $k {
        my $p = $home.promises[$first + $k] // last;
        draw-promise-row($cv, $home, $p, $first + $k == $home.lens, $top + $k);
    }
}

sub draw-promise-row(Canvas $cv, Home $home, ShownPromise $p, Bool $lensed, Int $r) {
    my $name-w = 18;
    my $test-w = 18;
    my $when-w = $cv.cols - 5 - $name-w - 1 - $test-w - 4;
    my ($glyph, $style) = |MARK-LOOK{$p.mark};
    if $lensed {
        $cv.put($r, 1, '❮', 'green+bold');
        $cv.put($r, 2, $glyph, $style);
        $cv.put($r, 3, '❯', 'green+bold');
    }
    else {
        $cv.put($r, 2, $glyph, $style);
    }
    $cv.put($r, 5, pad($p.name, $name-w), $lensed ?? 'bold' !! '');
    $cv.put($r, 5 + $name-w + 1, pad(phrase('tui.when-words', when => $p.when), $when-w), 'dim');
    $cv.put($r, $cv.cols - $test-w - 4, pad($p.test || phrase('tui.no-test-yet'), $test-w), 'dim');
    draw-result($cv, $home, $p, $r);
}

#| Whether the promise's test is running now, alone or with the rest.
sub its-test-is-running(Home $home, ShownPromise $p --> Bool) {
    return False unless $home.running;
    return False unless $p.has-test;
    ?($home.running eq $p.test | '*');
}

sub draw-result(Canvas $cv, Home $home, ShownPromise $p, Int $r) {
    return $cv.put($r, $cv.cols - 3, '◉', 'amber') if its-test-is-running($home, $p);
    my ($glyph, $style) = |RESULT-LOOK{$p.mark};
    $cv.put($r, $cv.cols - 3, $glyph, $style);
}

# ------------------------------------------------------------ the card

#| The promise under the lens, in its own words: rows of [label, text].
sub card-lines(Home $home, Int $cols --> List) {
    my $p = $home.lensed // return ();
    my $w = $cols - 12;
    my @rows = ['', $p.id, $p.exploring ?? 'exploring' !! 'established'],;     # the name, and its stage
    @rows.push(['WHEN', $p.when]) if $p.when;
    for lines-of-width($p.always, $w).head(2).kv -> $k, $line { @rows.push([$k ?? ' ' !! 'ALWAYS', $line]) }
    for ($p.protects ?? lines-of-width($p.protects, $w).head(2) !! ()).kv -> $k, $line { @rows.push([$k ?? ' ' !! 'PROTECTS', $line]) }
    @rows.List;
}

#| The demo's story so far, in place of a card.
sub feed-lines(Home $home, Int $cols --> List) {
    $home.feed.tail(5).map({ ['', fit($_, $cols - 2)] }).List;
}

sub draw-card(Canvas $cv, @card, Int $top) {
    draw-card-row($cv, $top + .key, |.value) for @card.pairs;
}

#| One row of the card: its name and stage, or a label and its words.  A
#| label, or ' ' to carry on, sets the words at column 11.
sub draw-card-row(Canvas $cv, Int $r, $label, $text, $stage?) {
    with $stage {
        $cv.put($r, 1, $text, 'bold');
        return $cv.put($r, $cv.cols - 1 - text-width($stage), $stage, 'dim');
    }
    $cv.put($r, 1, $label, 'dim');
    $cv.put($r, $label ne '' ?? 11 !! 1, $text);
}

# ------------------------------------------------------------ feedback

#| One line: what just happened, else where the lensed promise stands.
sub draw-feedback(Canvas $cv, Home $home, Int $r, $now) {
    if $home.mode eq 'word' {
        my $c = $cv.put($r, 1, '/', 'green+bold');
        $cv.put($r, $c, $home.word ~ '▌', 'bold');
        return;
    }
    return $cv.put($r, 1, '◉ ' ~ what-is-running($home.running) ~ spinner($now), 'amber') if $home.running;
    my $line = feedback-line($home, $now);
    $cv.put($r, 1, fit($line, $cv.cols - 2), feedback-style($line));
}

sub feedback-line(Home $home, $now --> Str) {
    return $home.flash if $home.flash and $now - $home.flash-at < TUI-FLASH-SECS;
    return $home.invite if $home.invite;
    return the-change-waits(:later($home.later)) if $home.change eq 'waits';
    return phrase('tui-change.signed-commit-it') if $home.change eq 'signed';
    my $p = $home.lensed // return phrase('tui.first-promise-away');
    return all-held(+$home.promises) if $home.all-held;
    standing-of($p.name, $p.mark, $p.test);
}

sub feedback-style(Str $line --> Str) {
    given $line.substr(0, 1) {
        when '✓' | '◆' | '◈' { 'green' }
        when '✕'             { 'red' }
        when '?' | '◇'       { 'amber' }
        default              { '' }
    }
}

sub what-is-running(Str $running --> Str) { $running eq 'change' ?? phrase('tui-change.reading-the-change') !! running-its-test($running) }

sub spinner($now --> Str) { ' ' ~ <. .. ...>[($now * 3).Int % 3] }

# ------------------------------------------------------------ the choices

sub draw-choices(Canvas $cv, Home $home, Int $top) {
    draw-choice-box($cv, $top, choices-title($home), choices-for($home), $home.choice);
}

#| A box of numbered choices under a title, with the cursor on one.  Any
#| screen with choices draws them this way, so they look the same
#| everywhere.  It is rows + 2 high.
sub draw-choice-box(Canvas $cv, Int $top, Str $title, @choices, Int $chosen, Int :$rows = 5) is export {
    my $named = ' ' ~ $title ~ ' ';
    my $inner = $cv.cols - 2;
    $cv.put($top, 0, '┏━' ~ $named ~ '━' x ($inner - 1 - text-width($named)) ~ '┓', 'green');
    for 1..$rows -> $k { $cv.put($top + $k, 0, '┃', 'green'); $cv.put($top + $k, $cv.cols - 1, '┃', 'green') }
    $cv.put($top + $rows + 1, 0, '┗' ~ '━' x $inner ~ '┛', 'green');
    draw-choice($cv, $_, $_.number == $chosen, $top + 1 + $_.number) for @choices;
}

sub draw-choice(Canvas $cv, Choice $choice, Bool $chosen, Int $r) {
    $cv.put($r, 2, '❯', 'green+bold') if $chosen;
    $cv.put($r, 4, $choice.number ~ '.', $chosen ?? 'bold' !! 'dim');
    $cv.put($r, 8, $choice.label, $chosen ?? 'bold' !! '');
    $cv.put($r, 34, '/' ~ $choice.word, 'dim') if $choice.word;
}

#| The rule across the screen that parts one chunk from the next.
sub rule-across(Canvas $cv, Int $r) is export { $cv.put($r, 0, '─' x $cv.cols, 'rule') }

# ------------------------------------------------------------ the keys

sub draw-keys(Canvas $cv, Home $home, Int $r) {
    my $keys = do given $home.mode {
        when 'word' { phrase('tui.keys-word') }
        when 'keys' { phrase('tui.keys-help') }
        default     { $home.demo ?? phrase('tui.keys-choose') !! phrase('tui.keys-home') }
    };
    $cv.centre($r, $keys, 'dim');
}

#| The keys in full, over the screen, which fades behind them.
sub draw-keys-explained(Canvas $cv) {
    $cv.fade($_) for ^($cv.rows - 1);
    my $w   = 60;
    my $top = ($cv.rows - keys-explained().elems - 4) div 2;
    my $left = ($cv.cols - $w) div 2;
    $cv.put($top, $left, '┏━ keys ' ~ '━' x ($w - 9) ~ '┓', 'green');
    $cv.put($top + 1, $left, '┃' ~ ' ' x ($w - 2) ~ '┃', 'green');
    for keys-explained().kv -> $k, $line {
        $cv.put($top + 2 + $k, $left, '┃' ~ pad('  ' ~ $line, $w - 2) ~ '┃', 'green');
        $cv.put($top + 2 + $k, $left + 1, pad('  ' ~ $line, $w - 2));
    }
    my $foot = $top + 2 + keys-explained().elems;
    $cv.put($foot, $left, '┃' ~ ' ' x ($w - 2) ~ '┃', 'green');
    $cv.put($foot + 1, $left, '┗' ~ '━' x ($w - 2) ~ '┛', 'green');
}
