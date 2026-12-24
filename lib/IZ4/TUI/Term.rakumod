# Copyright Nige Ltd. Author: Nigel Hamilton.
# The terminal, owned for the length of a full-screen session and given
# back exactly as it was: raw keys in, a canvas of cells out, only the rows
# that changed redrawn.  This is the 321 family's terminal (Do321::Term,
# carried into 123 as Do123::Term), brought into iz4 with one difference:
# the terminal is set raw with stty rather than with native calls, so the
# same iz4 builds for Windows, where the full screen is not offered.
unit module IZ4::TUI::Term;

use IZ4::TUI::Palette;

#| Whether the full screen runs here: a terminal on Linux or macOS.
sub screen-supported(--> Bool) is export {
    so ($*KERNEL.name eq 'linux' | 'darwin') && $*IN.t && $*OUT.t;
}

# ------------------------------------------------------------ text

#| The characters a terminal draws two columns wide: East Asian scripts.
my constant WIDE-RANGES = (0x1100..0x115F, 0x2E80..0xA4CF, 0xAC00..0xD7A3, 0xF900..0xFAFF, 0xFE30..0xFE4F,
                           0xFF00..0xFF60, 0xFFE0..0xFFE6, 0x1F300..0x1FAFF, 0x20000..0x3FFFD);

#| Columns a character takes: 2 for the wide scripts of East Asia, 1
#| otherwise.  Every mark iz4 draws is one column.
sub cell-width(Str $c --> Int) is export {
    my $o = $c.ord;
    return 1 if $o < 0x1100;
    WIDE-RANGES.first({ $o ~~ $_ }) ?? 2 !! 1;
}

#| Columns a string takes.
sub text-width(Str $s --> Int) is export { [+] $s.comb.map(&cell-width) }

#| Text cut to a width, with an ellipsis when it had to be cut.
sub fit(Str $s, Int $w --> Str) is export {
    return '' if $w <= 0;
    return $s if text-width($s) <= $w;
    my ($out, $used) = ('', 0);
    for $s.comb -> $c {
        my $cw = cell-width($c);
        last if $used + $cw > $w - 1;
        $out  ~= $c;
        $used += $cw;
    }
    $out ~ '…';
}

#| Text padded (or cut) to exactly a width.
sub pad(Str $s, Int $w --> Str) is export {
    my $t = fit($s, $w);
    $t ~ ' ' x ($w - text-width($t));
}

#| Words wrapped to a width.  A word longer than the line is cut to fit.
sub lines-of-width(Str $text, Int $w --> List) is export {
    $text.split("\n").map({ |paragraph-of-width($_, $w) }).List;
}

sub paragraph-of-width(Str $paragraph, Int $w --> List) {
    my @lines;
    my $line = '';
    for $paragraph.words -> $word {
        my $longer = $line eq '' ?? $word !! "$line $word";
        if text-width($longer) <= $w { $line = $longer; next }
        @lines.push($line) if $line ne '';
        $line = fit($word, $w);
    }
    (|@lines, $line).List;
}

# ------------------------------------------------------------ the canvas

#| A screen's worth of cells: a character and a style in each.  Drawing
#| writes here; the terminal is sent only the rows that changed.
class Canvas is export {
    has Int $.rows;
    has Int $.cols;
    has @!ch;      # a row's characters; '' marks the right half of a wide one
    has @!st;      # a row's styles, one a cell

    submethod TWEAK() { self.clear }

    method clear() {
        @!ch = (^$!rows).map({ [' ' xx $!cols] });
        @!st = (^$!rows).map({ ['' xx $!cols] });
    }

    #| Whether (row, column) is a place on the canvas to write from.
    method !is-on-screen(Int $r, Int $c --> Bool) {
        return False if $c < 0;
        0 <= $r < $!rows;
    }

    #| Write text at (row, column) in a style.  Returns the column after it.
    method put(Int $r, Int $c is copy, Str $text, Str $style = '' --> Int) {
        return $c unless self!is-on-screen($r, $c);
        for $text.comb -> $ch {
            my $w = cell-width($ch);
            last if $c + $w > $!cols;
            @!ch[$r][$c] = $ch;
            @!st[$r][$c] = $style;
            if $w == 2 { @!ch[$r][$c + 1] = ''; @!st[$r][$c + 1] = $style }
            $c += $w;
        }
        $c;
    }

    #| Text centred on a row.
    method centre(Int $r, Str $text, Str $style = '') {
        self.put($r, (($!cols - text-width($text)) div 2) max 0, $text, $style);
    }

    #| A row faded, as behind a pop-up or as the welcome gives way.
    method fade(Int $r) {
        return if $r < 0 or $r >= $!rows;
        @!st[$r] = @!st[$r].map({ $_ eq '' ?? 'dim' !! $_.contains('dim') ?? $_ !! "$_+dim" }).Array;
    }

    method char-at(Int $r, Int $c --> Str)  { (@!ch[$r][$c] // '').Str }
    method style-at(Int $r, Int $c --> Str) { (@!st[$r][$c] // '').Str }

    #| A row as plain text, its trailing spaces gone: what tests read.
    method line(Int $r --> Str) { @!ch[$r].join.subst(/\s+$/, '') }
    method text(--> Str) { (^$!rows).map({ self.line($_) }).join("\n") }

    #| What a row holds: two rows with the same key draw the same.
    method row-key(Int $r --> Str) { @!ch[$r].join ~ "\x1f" ~ @!st[$r].join(',') }

    #| A row as terminal bytes: one style change a run of cells, not a cell.
    method render-row(Int $r, Bool $colour --> Str) {
        my ($out, $cur) = ('', Str);
        for ^$!cols -> $c {
            my $ch = @!ch[$r][$c];
            next if $ch eq '';
            my $st = @!st[$r][$c];
            if not $cur.defined or $st ne $cur { $out ~= sgr($st, $colour); $cur = $st }
            $out ~= $ch;
        }
        $out ~ "\e[0m";
    }
}

# ------------------------------------------------------------ keys

#| One key a person pressed: a character, or a named key.
class Key is export {
    has Str $.name;        # char | enter | tab | backspace | esc | up | down | left | right | home | end | ctrl-c ...
    has Str $.text = '';
    method Str { $!name eq 'char' ?? $!text !! "<$!name>" }
}

#| Bytes from the terminal as keys.  Returns the keys, and the bytes left
#| over that begin a key not yet complete.
sub decode-keys(Blob $b --> List) is export {
    my @keys;
    my $i = 0;
    while $i < $b.elems {
        my ($key, $used) = key-at($b, $i);
        last without $key;                       # half a key: the rest is still to come
        @keys.push($key);
        $i += $used;
    }
    (@keys.List, $b.subbuf($i));
}

#| The key that begins at a byte, and how many bytes it takes; no key
#| when it is not all there yet.
sub key-at(Blob $b, Int $i --> List) {
    my $x = $b[$i];
    return escape-key($b, $i) if $x == 0x1b;
    my $named = plain-key($x);
    return (Key.new(:name($named)), 1) if $named;
    my $len = $x < 0x80 ?? 1 !! $x < 0xe0 ?? 2 !! $x < 0xf0 ?? 3 !! 4;     # one UTF-8 character
    return (Key, 0) if $i + $len > $b.elems;
    (Key.new(:name<char>, :text((try $b.subbuf($i, $len).decode('utf8')) // '?')), $len);
}

#| A byte below the printable that is a key of its own, or ''.
sub plain-key(Int $x --> Str) {
    given $x {
        when 0x0d | 0x0a { 'enter' }
        when 0x09        { 'tab' }
        when 0x7f | 0x08 { 'backspace' }
        when * < 0x20    { 'ctrl-' ~ (0x60 + $x).chr }
        default          { '' }
    }
}

#| The key an escape sequence stands for, and how many bytes it took; no
#| key when the sequence is not complete yet.  Esc alone is Esc.
sub escape-key(Blob $b, Int $i --> List) {
    return (Key.new(:name<esc>), 1) if $i + 1 >= $b.elems;
    my $y = $b[$i + 1];
    return (Key.new(:name<esc>), 1) unless $y == 0x5b | 0x4f;     # CSI or SS3
    my $j = $i + 2;
    $j++ while $j < $b.elems and ($b[$j] ~~ 0x30..0x3f);
    return (Key, 0) if $j >= $b.elems;
    my $params = $b.subbuf($i + 2, $j - $i - 2).decode('latin1');
    my $name = do given $b[$j].chr {
        when 'A' { 'up' }
        when 'B' { 'down' }
        when 'C' { 'right' }
        when 'D' { 'left' }
        when 'H' { 'home' }
        when 'F' { 'end' }
        when '~' { $params eq '5' ?? 'pgup' !! $params eq '6' ?? 'pgdn' !! '' }
        default  { '' }
    };
    ($name ?? Key.new(:$name) !! Key.new(:name<ignored>), $j - $i + 1);
}

# ------------------------------------------------------------ plain terminals

#| What each mark is drawn as where the terminal shows only ASCII: one
#| cell for one cell, so nothing moves.
my constant ASCII-MARKS = %(
    '◈' => '*', '◆' => '*', '◇' => 'o', '✕' => 'x', '✓' => 'v', '✗' => 'x', '❮' => '<', '❯' => '>',
    '●' => '*', '○' => 'o', '·' => '.', '…' => '.', '▌' => '|', '─' => '-', '━' => '=', '│' => '|',
    '┃' => '|', '┏' => '+', '┓' => '+', '┗' => '+', '┛' => '+', '▀' => '"', '▄' => '_', '█' => '#',
    '░' => '.', '↑' => '^', '↓' => 'v', '⏎' => '<',
);

sub ascii-marks(Str $s --> Str) is export { $s.comb.map({ ASCII-MARKS{$_} // $_ }).join }

#| Whether the locale says this terminal shows more than ASCII.
sub utf8-terminal(--> Bool) is export {
    my $locale = (%*ENV<LC_ALL> || %*ENV<LC_CTYPE> || %*ENV<LANG> || '').uc;
    $locale eq '' || $locale.contains('UTF-8') || $locale.contains('UTF8');
}

# ------------------------------------------------------------ the terminal

#| The terminal itself: raw while the full screen is up, given back as it
#| was however the session ends.
class Terminal is export {
    has Bool $.ascii  = !utf8-terminal();
    has Bool $.colour = !(%*ENV<NO_COLOR> // '').chars;
    has Int  $.rows   = 24;
    has Int  $.cols   = 80;
    has Str  $!saved;          # the settings stty gave back, to restore them
    has Bool $.active = False;
    has      @!drawn;          # each row's key as it was last drawn
    has      $!reader;         # the child that reads the keys, while one does
    has      $!reading;        # ...and its promise to end

    #| The window's size, as stty says it.
    method size(--> List) {
        my $p = run 'stty', 'size', :in($*IN), :out, :err;
        my @n = $p.out.slurp(:close).words;
        ($!rows, $!cols) = @n».Int if @n == 2 and @n.all > 0;
        ($!rows, $!cols);
    }

    method enter() {
        $!saved = run('stty', '-g', :in($*IN), :out, :err).out.slurp(:close).trim;
        run 'stty', 'raw', '-echo', :in($*IN), :err;
        $!active = True;
        self.size;
        # the alternate screen, the cursor hidden, the cursor's colour iz4's green
        $*OUT.print("\e[?1049h\e[?25l\e[2J");
        $*OUT.print("\e]12;#{shade-hex('green')}\a") if $!colour;
        $*OUT.flush;
        @!drawn = ();
    }

    method leave() {
        return unless $!active;
        $!active = False;
        $*OUT.print("\e]112\a") if $!colour;
        $*OUT.print("\e[0m\e[?25h\e[?1049l");
        $*OUT.flush;
        run 'stty', $!saved, :in($*IN), :err if $!saved;
    }

    #| Draw a canvas: only the rows that changed since the last frame.
    method draw(Canvas $cv, Int :$cursor-row = -1, Int :$cursor-col = 0) {
        my $out = '';
        if @!drawn.elems != $cv.rows { @!drawn = (); $out ~= "\e[2J" }
        for ^$cv.rows -> $r {
            my $key = $cv.row-key($r);
            next if (@!drawn[$r] // '') eq $key;
            @!drawn[$r] = $key;
            my $row = $cv.render-row($r, $!colour);
            $out ~= "\e[{$r + 1};1H\e[2K" ~ ($!ascii ?? ascii-marks($row) !! $row);
        }
        $out ~= $cursor-row >= 0 ?? "\e[{$cursor-row + 1};{$cursor-col + 1}H\e[?25h" !! "\e[?25l";
        $*OUT.print($out);
        $*OUT.flush;
    }

    #| Forget what was drawn, so the next frame draws every row.
    method invalidate() { @!drawn = () }

    #| Keys as they come, into a channel.  They are read by a small child
    #| process (cat) rather than a thread: a thread waiting on the terminal
    #| cannot be stopped, and would take the first key from an editor or a
    #| pager the session hands the terminal to.  A child can be stopped.
    method listen(Channel $keys) {
        my $pending = Buf.new;
        $!reader = Proc::Async.new('cat');
        $!reader.stdout(:bin).tap(-> $got {
            my ($found, $rest) = decode-keys(Buf.new($pending.list, $got.list));
            # an Esc alone at the end of a read is the Esc key, not the start of a sequence
            if $rest.elems == 1 and $rest[0] == 0x1b { $keys.send(Key.new(:name<esc>)); $rest = Buf.new }
            $keys.send($_) for @$found;
            $pending = Buf.new($rest.list);
        });
        $!reading = $!reader.start;
    }

    #| Stop reading keys, so the next program gets every one.
    method stop-listening() {
        return without $!reader;
        $!reader.kill(SIGTERM);
        my $stopped = await $!reading.then({ True });
        $!reader = Nil;
    }
}
