# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::TUIChange;

# What iz4 says under the key 'tui-change.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'tui-change.this-change' =>
        'this change',

    'tui-change.waits-on-your-yes' =>
        'waits on your yes',

    'tui-change.signed-ready' =>
        'your yes is recorded',

    'tui-change.reading-the-change' =>
        'reading this change, and running its tests',

    'tui-change.n-of' =>
        '{k} of {n}',

    'tui-change.signed-commit-it' =>
        '✓ Your yes is recorded. Press 0 to commit the change.',

    'tui-change.nothing-to-agree' =>
        '◆ Nothing in this change needs your yes.',

    'tui-change.already-signed' =>
        '✓ Your yes to this exact change is already recorded.',

    'tui-change.change-not-read' =>
        'Nothing was signed. The change is still staged, waiting for your yes.',

    'tui-change.edited-read-again' =>
        'Back from your editor. Stage what you changed, then read the change again: a yes covers one exact change.',

    'tui-change.the-change-is-held' =>
        '✕ This change is held: {test} fails. Make it pass, then read the change.',

    'tui-change.the-change-is-held-another-way' =>
        '✕ This change is held, and it is not a question for a yes: iz4 approve says why.',

    'tui-change.yes-that-is-right' =>
        'Yes, that is right',

    'tui-change.see-the-whole-diff' =>
        'See the whole diff',

    'tui-change.open-in-the-editor' =>
        'Open it in your editor',

    'tui-change.not-yet-leave-it' =>
        'Not yet: leave it staged',

    'tui-change.keys-walk' =>
        '[0-3] choose   [enter] do   [esc] back   nothing is signed until the last yes',

    'tui-change.enter-signs-esc-not-yet' =>
        '[enter] sign        [esc] not yet',

    'tui-change.keys-confirm' =>
        'enter signs · esc goes back · no other key does anything',

    'tui-change.commit-the-change' =>
        'Commit the change',

    'tui-change.see-what-changed' =>
        'See what changed',

    'tui-change.run-all-the-tests' =>
        'Run all the tests',

    'tui-change.not-now' =>
        'Not now: look around',

    'tui-change.read-this-change' =>
        'Read this change',

    # The line over the walk: how much there is to read, and the promise
    # that nothing is signed on the way.
    'tui-change.alters-n.thing' =>
        '1 thing',

    # Within alters-n.
    'tui-change.alters-n.this-change-alters-read' =>
        'This change alters {things}. Read each one; nothing is signed until the end.',

    'tui-change.n-more-lines.more-line-press-to' =>
        '... 1 more line: press 1 to see the whole diff',

    # Within n-more-lines.
    'tui-change.n-more-lines.more-lines-press-to' =>
        '... {n} more lines: press 1 to see the whole diff',

    # What the feedback line says while a change waits, or once it is signed.
    'tui-change.the-change-waits.this-change-still-waits' =>
        '◇ This change still waits on your yes: type /yes to read it.',

    # Within the-change-waits.
    'tui-change.the-change-waits.this-change-waits-on' =>
        '◇ This change waits on your yes. Press 0 to read it, one thing at a time.',

    'tui-change.sign-your-yes-to.sign-your-yes-to' =>
        'Sign your yes to 1 change:',

    # Within sign-your-yes-to.
    'tui-change.sign-your-yes-to.sign-your-yes-to-2' =>
        'Sign your yes to {n} changes:',

    # Who signs, in two short lines, or that nobody can yet.
    'tui-change.signed-with.with-your-key-it' =>
        'with your key, {key}. It covers',

    # Within signed-with.
    'tui-change.signed-with.this-exact-change-an' =>
        'this exact change; an edit asks again.',

    'tui-change.unsigned-here.no-signing-key-is' =>
        'No signing key is set up here: your yes is',

    # Within unsigned-here().
    'tui-change.unsigned-here.recorded-unsigned-iz-help' =>
        'recorded unsigned. iz4 help approve says more.',

    # Said by lib/IZ4/TUI/Change/Walk.rakumod.
    'tui-change.whole-diff.no-difference-in' =>
        'No difference in {self}.' ~ "\n",

;

sub tui-change-in-english(--> Hash) is export { %in-english }
