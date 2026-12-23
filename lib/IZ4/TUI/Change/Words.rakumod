# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the full screen says while a person reads a change of intent and
# signs their yes to it.  The items themselves are said in iz4 approve's
# own words; these are the words around them.
unit module IZ4::TUI::Change::Words;

constant THIS-CHANGE         is export = 'this change';
constant WAITS-ON-YOUR-YES   is export = 'waits on your yes';
constant SIGNED-READY        is export = 'your yes is recorded';
constant READING-THE-CHANGE  is export = 'reading this change, and running its tests';

#| The line over the walk: how much there is to read, and the promise
#| that nothing is signed on the way.
sub alters-n(Int $n --> Str) is export {
    my $things = $n == 1 ?? '1 thing' !! "$n things";
    "This change alters $things. Read each one; nothing is signed until the end.";
}

sub n-of(Int $k, Int $n --> Str) is export { "$k of $n" }

sub n-more-lines(Int $n --> Str) is export {
    $n == 1 ?? '... 1 more line: press 1 to see the whole diff' !! "... $n more lines: press 1 to see the whole diff";
}

# ------------------------------------------------------------ on the home screen

#| What the feedback line says while a change waits, or once it is signed.
sub the-change-waits(Bool :$later = False --> Str) is export {
    $later ?? '◇ This change still waits on your yes: type /yes to read it.'
           !! '◇ This change waits on your yes. Press 0 to read it, one thing at a time.';
}
constant SIGNED-COMMIT-IT    is export = '✓ Your yes is recorded. Press 0 to commit the change.';
constant NOTHING-TO-AGREE    is export = '◆ Nothing in this change needs your yes.';
constant ALREADY-SIGNED      is export = '✓ Your yes to this exact change is already recorded.';
constant CHANGE-NOT-READ     is export = 'Nothing was signed. The change is still staged, waiting for your yes.';
constant EDITED-READ-AGAIN   is export = 'Back from your editor. Stage what you changed, then read the change again: a yes covers one exact change.';

sub the-change-is-held(Str $test --> Str) is export {
    "✕ This change is held: $test fails. Make it pass, then read the change.";
}
constant THE-CHANGE-IS-HELD-ANOTHER-WAY is export =
    '✕ This change is held, and it is not a question for a yes: iz4 approve says why.';

# ------------------------------------------------------------ the walk's choices

constant YES-THAT-IS-RIGHT   is export = 'Yes, that is right';
constant SEE-THE-WHOLE-DIFF  is export = 'See the whole diff';
constant OPEN-IN-THE-EDITOR  is export = 'Open it in your editor';
constant NOT-YET-LEAVE-IT    is export = 'Not yet: leave it staged';
constant KEYS-WALK           is export = '[0-3] choose   [enter] do   [esc] back   nothing is signed until the last yes';

# ------------------------------------------------------------ the confirm

constant CONFIRM             is export = 'CONFIRM';
sub sign-your-yes-to(Int $n --> Str) is export { $n == 1 ?? 'Sign your yes to 1 change:' !! "Sign your yes to $n changes:" }

#| Who signs, in two short lines, or that nobody can yet.
sub signed-with(Str $key --> List) is export {
    ("with your key, $key. It covers", 'this exact change; an edit asks again.');
}
constant UNSIGNED-HERE is export = ('No signing key is set up here: your yes is', 'recorded unsigned. iz4 help approve says more.');

constant ENTER-SIGNS-ESC-NOT-YET is export = '[enter] sign        [esc] not yet';
constant KEYS-CONFIRM            is export = 'enter signs · esc goes back · no other key does anything';

# ------------------------------------------------------------ after the yes

constant COMMIT-THE-CHANGE   is export = 'Commit the change';
constant SEE-WHAT-CHANGED    is export = 'See what changed';
constant RUN-ALL-THE-TESTS   is export = 'Run all the tests';
constant NOT-NOW             is export = 'Not now: look around';
constant READ-THIS-CHANGE    is export = 'Read this change';
