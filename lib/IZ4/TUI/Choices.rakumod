# Copyright Nige Ltd. Author: Nigel Hamilton.
# The choices numbered 0 to 4 for what is under the lens.  0 is always the
# main thing to do, the one Enter does: iz4 counts from zero, as the
# foundation starts at Invariant Zero.  Each choice also has a word, typed
# after /, and the action the session carries out.  Fewer than five is
# fine: an empty number is left out rather than filled.
unit module IZ4::TUI::Choices;

use IZ4::TUI::Home;
use IZ4::TUI::Change::Words;
use IZ4::Words;

class Choice is export {
    has Int $.number;
    has Str $.label;
    has Str $.word = '';      # typed after /; '' for the main choice
    has Str $.action;         # what the session does
}

#| The choices for the home screen's present state.
sub choices-for(Home $home --> List) is export {
    return demo-choices($home.paused) if $home.demo;
    return change-choices($home.change) if $home.change-comes-first;
    my $p = $home.lensed // return no-promise-choices();
    given $p.mark {
        when 'broken'                   { broken-choices() }
        when 'held' | 'unknown'         { tested-choices() }
        default { $p.has-test ?? tested-choices() !! untested-choices() }
    }
}

#| The box's title: the name of what the choices are about.
sub choices-title(Home $home --> Str) is export {
    return 'the demo' if $home.demo;
    return phrase('tui-change.this-change') if $home.change-comes-first;
    ($home.lensed // return 'a first promise').name;
}

my sub numbered(**@rows --> List) {
    @rows.kv.map(-> $n, ($label, $word, $action) { Choice.new(:number($n), :$label, :$word, :$action) }).List;
}

sub tested-choices(--> List) {
    numbered(('Run its test again',   '',        'run-its-test'),
             ('Open its test',        'test',    'open-its-test'),
             ('Change its words',     'reword',  'change-its-words'),
             ('See its history',      'log',     'see-its-history'),
             ('A new promise',        'new',     'new-promise'));
}

sub broken-choices(--> List) {
    numbered(('Run it again',              '',      'run-its-test'),
             ('Open the test',             'test',  'open-its-test'),
             ('Show what the test said',   'said',  'show-what-it-said'),
             ('See what changed',          'diff',  'see-what-changed'),
             ('Change its words',          'reword','change-its-words'));
}

sub untested-choices(--> List) {
    numbered(('Give it a test',       '',        'give-it-a-test'),
             ('Change its words',     'reword',  'change-its-words'),
             ('See its history',      'log',     'see-its-history'),
             ('Run all the tests',    'all',     'run-all-tests'),
             ('A new promise',        'new',     'new-promise'));
}

sub no-promise-choices(--> List) {
    numbered(('Find a promise',        '',            'new-promise'),
             ('See a starter pack',    'pack',        'see-a-pack'),
             ('Read the foundation',   'foundation',  'read-the-foundation'));
}

#| A staged change of intent, waiting for the person's yes or signed and
#| ready to commit.
sub change-choices(Str $change --> List) {
    my @first = $change eq 'signed' ?? (phrase('tui-change.commit-the-change'), 'commit', 'commit-the-change')
                                    !! (phrase('tui-change.read-this-change'),  'yes',    'read-the-change');
    numbered(@first,
             ($change eq 'signed' ?? phrase('tui-change.see-what-changed') !! phrase('tui-change.see-the-whole-diff'), 'diff', 'see-the-staged-diff'),
             (phrase('tui-change.run-all-the-tests'), 'all',   'run-all-tests'),
             (phrase('tui-change.not-now'),           'later', 'look-around'));
}

#| While a change is read, one item at a time.
sub walk-choices(--> List) is export {
    numbered((phrase('tui-change.yes-that-is-right'),  '',      'yes-to-this'),
             (phrase('tui-change.see-the-whole-diff'), 'diff',  'see-this-diff'),
             (phrase('tui-change.open-in-the-editor'), 'edit',  'edit-this'),
             (phrase('tui-change.not-yet-leave-it'),   'later', 'not-yet'));
}

sub demo-choices(Bool $paused --> List) {
    numbered(('Show me what happens next', '',       'demo-next'),
             ($paused ?? 'Carry on with the story' !! 'Pause the story', 'pause', 'demo-pause'),
             ('Start it again',            'again',  'demo-again'),
             ('Read the bakery\'s IZ4',    'read',   'demo-read'),
             ('Leave the demo',            'quit',   'leave'));
}

#| The choice a typed word names, if one does.
sub choice-for-word(Home $home, Str $word --> Choice) is export {
    my $w = $word.trim.subst(/^ '/'/, '').lc;
    return Choice if $w eq '';
    return Choice.new(:number(-1), :label('Leave'), :word<quit>, :action<leave>) if $w eq 'quit' | 'q' | 'exit';
    my @also = $home.change && !$home.demo ?? change-choices($home.change) !! ();    # /yes still reads a change put off for later
    (|choices-for($home), |@also).first({ .word eq $w }) // Choice;
}
