# Copyright Nige Ltd. Author: Nigel Hamilton.
# One full-screen session of iz4: the welcome, then the home screen, until
# the person leaves.  From home a person can read a staged change of
# intent one thing at a time and sign their yes to it, or make a new
# promise one question at a time.  Each turn takes the keys that came,
# sees whether work in the background has finished, moves the demo on,
# and draws.  Work that takes time (a test, reading a change, the coach
# thinking) runs in the background, so the screen stays alive.
unit module IZ4::TUI::Session;

use IZ4::Settings;
use IZ4::TUI::Term;
use IZ4::TUI::Home;
use IZ4::TUI::Draw;
use IZ4::TUI::Choices;
use IZ4::TUI::Welcome;
use IZ4::TUI::Welcome::Once;
use IZ4::TUI::Reading;
use IZ4::TUI::Demo;
use IZ4::TUI::HandOver;
use IZ4::TUI::Words;
use IZ4::TUI::Change::Walk;
use IZ4::TUI::Change::Draw;
use IZ4::TUI::Change::Words;
use IZ4::TUI::Asking::Conversation;
use IZ4::TUI::Asking::Draw;
use IZ4::Words;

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
    has Str      $!screen  = 'home';     # home, change (read and signed) or asking (a new promise)
    has          $!reading;              # the staged change, being read in the background
    has ChangeWalk   $!walk;             # the change being read
    has Conversation $!talk;             # the new promise being asked for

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
            self!see-if-the-change-is-read;
            self!hear-the-coach;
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
        return if welcomed-before() and none($!welcome, $!demo);
        ready-the-welcome();
        $!welcome-began = now;
        mark-welcomed() unless $!demo;
    }

    method !welcome-ms(--> Int) { $!welcome-began.defined ?? ((now - $!welcome-began) * 1000).Int !! WELCOME-END }

    # ------------------------------------------------------------ drawing

    method !draw() {
        ($!term.size, $!sized-at = now) if now - $!sized-at > 0.5;
        my $cv = Canvas.new(:rows($!term.rows), :cols($!term.cols));
        return self!say-too-small($cv) if $cv.rows < TUI-MIN-ROWS or $cv.cols < TUI-MIN-COLS;
        my $ms = self!welcome-ms;
        return self!draw-the-welcome($cv, $ms) if $ms < welcome-length();
        given $!screen {
            when 'change' { draw-walk($cv, $!walk) }
            when 'asking' { draw-asking($cv, $!talk) }
            default       { self!draw-home($cv, $ms) }
        }
        $!term.draw($cv);
    }

    method !draw-the-welcome(Canvas $cv, Int $ms) {
        draw-welcome($cv, $ms, greeting-for($!home));
        $!term.draw($cv);
    }

    method !draw-home(Canvas $cv, Int $ms) {
        draw-home($cv, $!home);
        $cv.fade($_) for $ms < WELCOME-END ?? ^$cv.rows !! ();   # the home screen comes in quietly
        $!welcome-began = Nil if $ms >= WELCOME-END;
    }

    method !say-too-small(Canvas $cv) {
        $cv.clear;
        $cv.put(0, 0, fit(phrase('tui.too-small'), $cv.cols));
        $!term.draw($cv);
    }

    # ------------------------------------------------------------ the keys

    method !take-the-keys() {
        while not $!leaving and $!keys.poll -> $key { self!take($key) }
    }

    #| One key.  While the welcome plays, any key ends it and does nothing else.
    method !take(Key $key) {
        return $!welcome-began = now - WELCOME-END / 1000 if self!welcoming;     # as if it had played to its end
        return self!walk-key($key)   if $!screen eq 'change';
        return self!asking-key($key) if $!screen eq 'asking';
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
        my $choice = choice-for-word($!home, $!home.word) // return $!home.say(phrase('tui.not-a-word'));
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
            when 'change-its-words'    { self!hand-over(phrase('tui.do.your-editor'), { edit-at($!iz4, $p.line) }) }
            when 'new-promise'         { self!ask-for-a-promise }
            when 'read-the-change'     { self!read-the-change }
            when 'see-the-staged-diff' { self!show(output-of-git($!iz4.parent, 'diff', '--cached')) }
            when 'look-around'         { $!home.later = True }
            when 'commit-the-change'   { self!hand-over('git commit', { commit-with-git($!iz4.parent) }) }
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
        $!home.say(phrase('tui.back-from', what => $what));
    }

    method !show(Str $text) { self!hand-over('reading', { read-in-the-pager($text) }) }

    # ------------------------------------------------------------ a change, read and signed

    #| Read the staged change in the background, its tests run as the gate
    #| runs them; the walk begins when it is read.
    method !read-the-change() {
        return if $!work or $!reading;
        my ($iz4, $domain) = ($!iz4, $!home.domain);
        $!home.running = 'change';
        $!reading = start { walk-the-change($iz4, :$domain) };
    }

    method !see-if-the-change-is-read() {
        return unless $!reading;
        return if $!reading.status ~~ Planned;
        my $read = $!reading;
        ($!reading, $!home.running) = (Nil, '');
        return $!home.say(phrase('tui.see-if-the-change-is-read.the-change-could-not', read => $read.cause.message)) if $read.status ~~ Broken;
        return $!home.say($read.result) if $read.result ~~ Str;
        ($!walk, $!screen) = ($read.result, 'change');
    }

    method !walk-key(Key $key) {
        return self!confirm-key($key) if $!walk.confirming;
        given $key.name {
            when 'enter' { self!do-in-the-walk((walk-choices()[$!walk.choice] // return).action) }
            when 'esc'   { self!leave-the-walk(phrase('tui-change.change-not-read')) unless $!walk.back }
            when 'char'  { $!walk.choice = +$key.text if $key.text ~~ /^ <[0..3]> $/ }
        }
    }

    #| The confirm takes two keys: enter, once the person has had a moment
    #| to see it, signs; esc goes back.  Nothing else does anything.
    method !confirm-key(Key $key) {
        given $key.name {
            when 'enter' { self!sign if $!walk.may-sign }
            when 'esc'   { $!walk.back }
        }
    }

    method !do-in-the-walk(Str $action) {
        given $action {
            when 'yes-to-this'   { $!walk.yes-to-this }
            when 'see-this-diff' { self!show($!walk.whole-diff) }
            when 'edit-this'     { self!edit-what-is-read }
            when 'not-yet'       { self!leave-the-walk(phrase('tui-change.change-not-read')) }
        }
    }

    #| The person's editor on the file the item is about.  A yes covers one
    #| exact change, so after an edit the walk ends, to be read again.
    method !edit-what-is-read() {
        my $file = $!walk.file;
        self!leave-the-walk(phrase('tui-change.edited-read-again'), :hand-over({ edit-at($file) }));
    }

    #| Sign, with the terminal handed to approve's own way of recording a
    #| yes, then home, where the change is now ready to commit.
    method !sign() {
        my $walk = $!walk;
        self!leave-the-walk('', :hand-over({ sign-in-the-terminal($walk) }));
        $!home.say($!home.change eq 'signed' ?? phrase('tui-change.signed-commit-it') !! phrase('tui-change.change-not-read'));
    }

    method !leave-the-walk(Str $said, :&hand-over) {
        ($!walk, $!screen) = (ChangeWalk, 'home');
        $!home.later = False;
        self!hand-over(phrase('tui.leave-the-walk.the-change'), &hand-over) with &hand-over;
        $!home.say($said) if $said;
    }

    # ------------------------------------------------------------ a new promise

    method !ask-for-a-promise() {
        $!talk   = Conversation.new(:iz4($!iz4), :domain($!home.domain)).begin;
        $!screen = 'asking';
    }

    method !hear-the-coach() {
        return unless $!talk;
        $!talk.take-what-was-said;
        return unless $!talk.is-over;
        my $talk = $!talk;
        ($!talk, $!screen) = (Conversation, 'home');
        $!home = self!read-home;
        with $!home.promises.first(*.id eq $talk.added, :k) { $!home.lens = $_ }
        $!home.say($talk.ended);
    }

    method !asking-key(Key $key) {
        given $key.name {
            when 'enter'            { $!talk.answer }
            when 'esc' | 'ctrl-c'   { $!talk.leave }
            when 'backspace'        { $!talk.typed = $!talk.typed.chop }
            when 'char'             { $!talk.typed ~= $key.text }
        }
    }

    # ------------------------------------------------------------ tests

    #| Run one promise's tests, or every test, in the background.
    method !run-tests(ShownPromise $p) {
        return if $!work;
        return $!home.say(phrase('tui.no-test-to-run')) if $p.defined and not $p.has-test;
        my $iz4 = $!iz4;
        $!work-on = $p.defined ?? $p.name !! '*';
        $!home.running = $p.defined ?? $p.test !! '*';
        $!work = $p.defined ?? start { run-tests-of($iz4, $p.id) } !! start { run-all-tests($iz4) };
    }

    method !see-if-the-work-is-done() {
        return unless $!work;
        return if $!work.status ~~ Planned;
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
        return unless $!demo;
        return if $!home.paused;
        return if $!welcome-began.defined;
        self!to-scene($!scene + 1) if now - $!scene-at > DEMO-SCENE-SECS and $!scene < demo-scenes() - 1;
    }

    method !to-scene(Int $k) {
        $!scene    = ($k max 0) min demo-scenes() - 1;
        $!scene-at = now;
        $!home     = self!demo-home;
    }
}

# ------------------------------------------------------------ signing

#| Record the yes with the terminal handed over: approve's own words, a
#| key that may ask for its passphrase, and enter to come back.  If it
#| cannot be recorded, the person reads why.
sub sign-in-the-terminal(ChangeWalk $walk) {
    CATCH { default { note phrase('tui.sign-in-the-terminal.iz-could-not-record', value => .message); wait-for-enter() } }
    sign-what-was-read($walk);
    wait-for-enter();
}

# ------------------------------------------------------------ what was said

#| The line that says what a run of tests showed: about one promise, or
#| about them all.  It says only what ran.
sub what-the-run-showed(Home $home, Str $about, @checks --> Str) {
    return all-held(+$home.promises, :just-now) if $home.all-held and @checks;
    my $p = $home.promises.first(*.name eq $about) // return n-checked(@checks);
    my %check = @checks.first({ .<file> eq $p.test }) // return phrase('tui.not-assessed', name => $p.name, detail => phrase('tui.what-the-run-showed.its-test-did-not'));
    given %check<outcome> {
        when 'passed' { phrase('tui.it-held', name => $p.name, test => $p.test) }
        when 'failed' { phrase('tui.it-broke', name => $p.name, test => $p.test) }
        default       { phrase('tui.not-assessed', name => $p.name, detail => %check<detail> // %check<outcome>) }
    }
}

sub n-checked(@checks --> Str) {
    my $failed = +@checks.grep(*.<outcome> eq 'failed');
    $failed ?? phrase('tui.n-checked.tests-ran-failed', n => +@checks, failed => $failed) !! phrase('tui.n-checked.tests-ran', n => +@checks);
}

#| A promise's history: every commit that changed the lines of its card.
sub history-of(IO::Path $iz4, ShownPromise $p --> Str) {
    output-of-git($iz4.parent, 'log', '--date=short', "-L{$p.line},{$p.last-line}:{$iz4.basename}");
}

#| What a failed test said when it last ran, to read.
sub what-it-said(ShownPromise $p --> Str) {
    return phrase('tui.what-it-said.has-nothing-on-record', p => $p.test) unless $p.detail;
    phrase('tui.what-it-said.what-said-when-it', p => $p.test) ~ $p.detail.split(' | ').join("\n") ~ "\n";
}

sub the-test(ShownPromise $p --> Str) { $p.test || phrase('tui.the-test.its-test') }
