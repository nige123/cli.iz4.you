# One full-screen session of iz4: the welcome, then the home screen, until
# the person leaves.  Each turn takes the keys that came, sees whether a
# test that was running has finished, moves the demo on, and draws.  Work
# that takes time (a test) runs in the background, so the screen stays
# alive and the person can still look around while it runs.
unit module IZ4::TUI::Session;

use IZ4::Settings;
use IZ4::TUI::Term;
use IZ4::TUI::Home;
use IZ4::TUI::Draw;
use IZ4::TUI::Choices;
use IZ4::TUI::Welcome;
use IZ4::TUI::Reading;
use IZ4::TUI::Demo;
use IZ4::TUI::HandOver;
use IZ4::TUI::Words;

class Session is export {
    has IO::Path $.iz4;                  # the project's IZ4; none in the demo
    has Bool     $.demo    = False;
    has Bool     $.welcome = False;      # shown whatever; else once on a machine
    has Terminal $!term    = Terminal.new;
    has Channel  $!keys    = Channel.new;
    has Home     $!home;
    has          $!welcome-began;        # when the welcome began; undefined once it is over
    has          $!work;                 # a test running in the background
    has Str      $!work-on = '';         # ...the promise it is about, or '*' for all
    has Int      $!scene   = 0;          # the demo's scene
    has          $!scene-at = now;
    has Bool     $!leaving = False;
    has          $!sized-at = 0;

    method run() {
        $!home = self!read-home;
        $!term.enter;
        $!term.listen($!keys);
        LEAVE { $!term.stop-listening; $!term.leave }
        signal(SIGTERM, SIGHUP).tap({ $!term.stop-listening; $!term.leave; exit 1 });
        self!begin-welcome;
        until $!leaving {
            self!take-the-keys;
            self!see-if-the-work-is-done;
            self!move-the-demo-on;
            self!draw;
            sleep TUI-FRAME;
        }
    }

    # ------------------------------------------------------------ reading

    method !read-home(--> Home) {
        return self!demo-home if $!demo;
        my $lensed = $!home ?? ($!home.lensed // ShownPromise).name !! Str;
        my $home   = home-from($!iz4);
        my $at     = $lensed ?? $home.promises.first(*.name eq $lensed, :k) !! Nil;
        $at.defined ?? ($home.lens = $at) !! $home.lens-on-trouble;
        $home;
    }

    method !demo-home(--> Home) {
        my $home = demo-scene($!scene);
        $home.paused = $!home.paused if $!home;
        $home;
    }

    # ------------------------------------------------------------ the welcome

    method !begin-welcome() {
        return unless $!welcome || $!demo || !welcomed-before();
        ready-the-welcome();
        $!welcome-began = now;
        mark-welcomed() unless $!demo;
    }

    method !welcome-ms(--> Int) { $!welcome-began.defined ?? ((now - $!welcome-began) * 1000).Int !! WELCOME-END }

    # ------------------------------------------------------------ drawing

    method !draw() {
        ($!term.size, $!sized-at = now) if now - $!sized-at > 0.5;
        my $cv = Canvas.new(:rows($!term.rows), :cols($!term.cols));
        return self!say-too-small($cv) if $cv.rows < TUI-MIN-ROWS || $cv.cols < TUI-MIN-COLS;
        my $ms = self!welcome-ms;
        if $ms < welcome-length() { draw-welcome($cv, $ms, greeting-for($!home)) }
        else {
            draw-home($cv, $!home);
            $cv.fade($_) for $ms < WELCOME-END ?? ^$cv.rows !! ();   # the home screen comes in quietly
            $!welcome-began = Nil if $ms >= WELCOME-END;
        }
        $!term.draw($cv);
    }

    method !say-too-small(Canvas $cv) {
        $cv.clear;
        $cv.put(0, 0, fit(TOO-SMALL, $cv.cols));
        $!term.draw($cv);
    }

    # ------------------------------------------------------------ the keys

    method !take-the-keys() {
        while !$!leaving && $!keys.poll -> $key { self!take($key) }
    }

    #| One key.  While the welcome plays, any key ends it and does nothing else.
    method !take(Key $key) {
        return $!welcome-began = now - WELCOME-END / 1000 if self!welcoming;     # as if it had played to its end
        given $!home.mode {
            when 'keys' { $!home.mode = 'home' }
            when 'word' { self!word-key($key) }
            default     { self!home-key($key) }
        }
    }

    method !welcoming(--> Bool) { $!welcome-began.defined && self!welcome-ms < welcome-length() }

    method !home-key(Key $key) {
        given $key.name {
            when 'up'                  { $!home.move-lens(-1) }
            when 'down'                { $!home.move-lens(1) }
            when 'enter'               { self!do(self!chosen) }
            when 'esc' | 'ctrl-c' | 'ctrl-d' { $!leaving = True }
            when 'char'                { self!home-char($key.text) }
        }
    }

    method !home-char(Str $c) {
        given $c {
            when '0' .. '4' { $!home.choice = +$c if choices-for($!home).first(*.number == +$c) }
            when '/'        { $!home.mode = 'word'; $!home.word = '' }
            when '?'        { $!home.mode = 'keys' }
        }
    }

    method !word-key(Key $key) {
        given $key.name {
            when 'esc'       { $!home.mode = 'home' }
            when 'backspace' { $!home.word = $!home.word.chop }
            when 'enter'     { self!do-the-word }
            when 'char'      { $!home.word ~= $key.text }
        }
    }

    method !do-the-word() {
        $!home.mode = 'home';
        my $choice = choice-for-word($!home, $!home.word) // return $!home.say(NOT-A-WORD);
        self!do($choice);
    }

    method !chosen(--> Choice) { choices-for($!home).first(*.number == $!home.choice) // Choice }

    # ------------------------------------------------------------ doing

    method !do(Choice $choice) {
        return without $choice;
        $!home.choice = 0;
        my $p = $!home.lensed;
        given $choice.action {
            when 'leave'               { $!leaving = True }
            when 'run-its-test'        { self!run-tests($p) }
            when 'run-all-tests'       { self!run-tests(ShownPromise) }
            when 'open-its-test'       { self!hand-over(the-test($p), { edit-at($!iz4.parent.add($p.test)) }) }
            when 'give-it-a-test'      { self!hand-over('iz4 test', { run-iz4('test', $p.id) }) }
            when 'change-its-words'    { self!hand-over('your editor', { edit-at($!iz4, $p.line) }) }
            when 'new-promise'         { self!hand-over('iz4 add', { run-iz4('add') }) }
            when 'see-its-history'     { self!show(history-of($!iz4, $p)) }
            when 'show-what-it-said'   { self!show(what-it-said($p)) }
            when 'see-what-changed'    { self!show(output-of-git($!iz4.parent, 'diff', 'HEAD')) }
            when 'see-a-pack'          { self!show(output-of-iz4('suggest', 'saas')) }
            when 'read-the-foundation' { self!show(output-of-iz4('foundation')) }
            default                    { self!do-in-the-demo($choice.action) }
        }
    }

    method !hand-over(Str $what, &doing) {
        $!term.stop-listening;
        $!term.leave;
        doing();
        $!term.enter;
        $!term.listen($!keys);
        $!home = self!read-home;
        $!home.say(back-from($what));
    }

    method !show(Str $text) { self!hand-over('reading', { read-in-the-pager($text) }) }

    # ------------------------------------------------------------ tests

    #| Run one promise's tests, or every test, in the background.
    method !run-tests(ShownPromise $p) {
        return if $!work;
        return $!home.say(NO-TEST-TO-RUN) if $p.defined && !$p.has-test;
        my $iz4 = $!iz4;
        $!work-on = $p.defined ?? $p.name !! '*';
        $!home.running = $p.defined ?? $p.test !! '*';
        $!work = $p.defined ?? start { run-tests-of($iz4, $p.id) } !! start { run-all-tests($iz4) };
    }

    method !see-if-the-work-is-done() {
        return unless $!work && $!work.status !~~ Planned;
        my @checks = $!work.status ~~ Kept ?? $!work.result.list !! ();
        my $about  = $!work-on;
        ($!work, $!work-on) = (Nil, '');
        $!home = self!read-home;
        $!home.say(what-the-run-showed($!home, $about, @checks));
    }

    # ------------------------------------------------------------ the demo

    method !do-in-the-demo(Str $action) {
        given $action {
            when 'demo-next'  { self!to-scene($!scene + 1) }
            when 'demo-pause' { $!home.paused = !$!home.paused; $!scene-at = now }
            when 'demo-again' { self!to-scene(0) }
            when 'demo-read'  { self!show(demo-iz4-text()) }
        }
    }

    method !move-the-demo-on() {
        return unless $!demo && !$!home.paused && !$!welcome-began.defined;
        self!to-scene($!scene + 1) if now - $!scene-at > DEMO-SCENE-SECS && $!scene < demo-scenes() - 1;
    }

    method !to-scene(Int $k) {
        $!scene    = ($k max 0) min demo-scenes() - 1;
        $!scene-at = now;
        $!home     = self!demo-home;
    }
}

# ------------------------------------------------------------ what was said

#| The line that says what a run of tests showed: about one promise, or
#| about them all.  It says only what ran.
sub what-the-run-showed(Home $home, Str $about, @checks --> Str) {
    return all-held(+$home.promises, :just-now) if $home.all-held && @checks;
    my $p = $home.promises.first(*.name eq $about) // return n-checked(@checks);
    my %check = @checks.first({ .<file> eq $p.test }) // return not-assessed($p.name, 'its test did not run');
    given %check<outcome> {
        when 'passed' { it-held($p.name, $p.test) }
        when 'failed' { it-broke($p.name, $p.test) }
        default       { not-assessed($p.name, %check<detail> // %check<outcome>) }
    }
}

sub n-checked(@checks --> Str) {
    my $failed = +@checks.grep(*.<outcome> eq 'failed');
    $failed ?? "✕ {+@checks} tests ran: $failed failed." !! "✓ {+@checks} tests ran.";
}

#| A promise's history: every commit that changed the lines of its card.
sub history-of(IO::Path $iz4, ShownPromise $p --> Str) {
    output-of-git($iz4.parent, 'log', '--date=short', "-L{$p.line},{$p.last-line}:{$iz4.basename}");
}

#| What a failed test said when it last ran, to read.
sub what-it-said(ShownPromise $p --> Str) {
    return "{$p.test} has nothing on record: press 0 to run it.\n" unless $p.detail;
    "What {$p.test} said when it last ran:\n\n" ~ $p.detail.split(' | ').join("\n") ~ "\n";
}

sub the-test(ShownPromise $p --> Str) { $p.test || 'its test' }

# ------------------------------------------------------------ once on a machine

#| Where iz4 remembers that this machine has seen the welcome.
sub welcomed-file(--> IO::Path) {
    my $state = %*ENV<XDG_STATE_HOME> ?? %*ENV<XDG_STATE_HOME>.IO !! $*HOME.add('.local').add('state');
    $state.add('iz4').add('welcomed');
}

sub welcomed-before(--> Bool) { welcomed-file().e }

sub mark-welcomed() {
    my $file = welcomed-file();
    try { $file.parent.mkdir; $file.spurt(DateTime.now.utc.Str ~ "\n") };
}
