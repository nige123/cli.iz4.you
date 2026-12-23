# Copyright Nige Ltd. Author: Nigel Hamilton.
# The welcome, once on a machine.  The first time iz4 opens on a terminal,
# by `iz4` alone or by `iz4 tui`, the welcome plays; after that it plays
# only when asked for (`iz4 tui welcome`).  iz4 remembers that it has
# played in a small file under the person's state directory.
unit module IZ4::TUI::Welcome::Once;

use IZ4::Settings;
use IZ4::TUI::Term;
use IZ4::TUI::Welcome;

#| Where iz4 remembers that this machine has seen the welcome.
sub welcomed-file(--> IO::Path) {
    my $state = %*ENV<XDG_STATE_HOME> ?? %*ENV<XDG_STATE_HOME>.IO !! $*HOME.add('.local').add('state');
    $state.add('iz4').add('welcomed');
}

sub welcomed-before(--> Bool) is export { welcomed-file().e }

sub mark-welcomed() is export {
    my $file = welcomed-file();
    try { $file.parent.mkdir; $file.spurt(DateTime.now.utc.Str ~ "\n") };
}

#| Play the welcome on its own, full screen, to the end of the brand or
#| until a key is pressed: what `iz4` alone shows the first time, before
#| its help.  Only on a terminal that can show it, and only once.
sub welcome-the-first-time(Greeting $g) is export {
    return unless screen-supported();
    return if welcomed-before();
    my $term = Terminal.new;
    my ($rows, $cols) = $term.size;
    return if ($rows // 0) < TUI-MIN-ROWS or ($cols // 0) < TUI-MIN-COLS;     # too small to be seen as meant
    mark-welcomed();
    play-the-welcome($term, $g);
}

sub play-the-welcome(Terminal $term, Greeting $g) {
    my $keys = Channel.new;
    ready-the-welcome();
    $term.enter;
    $term.listen($keys);
    LEAVE { $term.stop-listening; $term.leave }
    my $began = now;
    loop {
        my $ms = ((now - $began) * 1000).Int;
        last if $keys.poll.defined or $ms >= welcome-length();      # any key ends it
        draw-a-frame($term, $ms, $g);
        sleep TUI-FRAME;
    }
}

sub draw-a-frame(Terminal $term, Int $ms, Greeting $g) {
    my $cv = Canvas.new(:rows($term.rows), :cols($term.cols));
    draw-welcome($cv, $ms, $g);
    $term.draw($cv);
}
