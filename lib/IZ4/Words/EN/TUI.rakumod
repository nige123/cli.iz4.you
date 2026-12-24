# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::TUI;

# What iz4 says under the key 'tui.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'tui.strapline' =>
        'what your software is for, who it is for, and what must stay true.',

    'tui.first-promise-away' =>
        'Your first promise is one question away.',

    'tui.foundation-word-for-word' =>
        'held word for word',

    'tui.foundation-altered' =>
        'not word for word: iz4 foundation restore puts it back',

    'tui.nothing-waits-now' =>
        'nothing waits on you',

    'tui.none-of-its-own-yet' =>
        'no promises of its own yet',

    'tui.no-test-yet' =>
        'no test yet',

    'tui.when-words' =>
        'when {when}',

    'tui.it-held' =>
        '✓ {name} held: {test} passed just now.',

    'tui.it-broke' =>
        '✕ {name} is broken: {test} failed just now.',

    'tui.not-assessed' =>
        '? {name} could not be checked: {detail}',

    'tui.back-from' =>
        'Back from {what}. iz4 has read the IZ4 again.',

    'tui.no-test-to-run' =>
        'No test names this promise yet. Choose "Give it a test".',

    'tui.not-a-word' =>
        'That is not one of the words here. Press ? to see them.',

    'tui.press-to-return' =>
        'Press enter to go back to iz4.',

    'tui.too-small' =>
        'iz4 needs a window of at least 80 by 24.',

    'tui.not-here' =>
        'The full screen needs a terminal on Linux or macOS. Every command still works here: iz4 help.',

    'tui.there-is-no-iz4-yet' =>
        'There is no IZ4 here yet. Start one with: iz4 init',

    'tui.keys-home' =>
        '[↑↓] a promise   [0-4] choose   [enter] do   / a word   ? keys',

    'tui.keys-choose' =>
        '[0-4] choose   [enter] do   [esc] leave',

    'tui.keys-word' =>
        'type a word   [enter] do   [esc] back',

    'tui.keys-help' =>
        '[esc] back',

    'tui.demo-notice' =>
        'a demo: nothing here is yours',

    'tui.demo-invite' =>
        '◈ This is iz4 at work on a made-up bakery. Watch, or press enter.',

    'tui.demo-done' =>
        '◈ That is the demo. iz4 held the promise until a person said otherwise.',

    # The foundation's five, in the order every IZ4 holds them, as the
    # welcome names them beside their place in the mark.
    'tui.foundation-words.humans-first' =>
        'humans first',

    # Within foundation-words().
    'tui.foundation-words.do-no-harm' =>
        'do no harm',

    # Within foundation-words().
    'tui.foundation-words.human-agency' =>
        'human agency',

    'tui.welcome-to' =>
        '{domain} · welcome, {person}',

    # What the welcome says of the person's own promises: only what the last
    # run of their tests showed.  The welcome runs nothing.
    'tui.as-last-checked.held-when-last-checked' =>
        '{held} held when last checked',

    # Within as-last-checked.
    'tui.as-last-checked.not-shown-held-yet' =>
        '{others} not shown held yet',

    'tui.n-broken.promise-broken' =>
        '1 promise broken',

    # Within n-broken.
    'tui.n-broken.promises-broken' =>
        '{n} promises broken',

    'tui.n-unchecked.not-checked-yet' =>
        '1 not checked yet',

    # Within n-unchecked.
    'tui.n-unchecked.not-checked-yet-2' =>
        '{n} not checked yet',

    # The line under the card that says where the promise stands, and the
    # one thing to do about it.
    'tui.standing-of.held-when-its-test' =>
        '◆ {name} held when its test last ran.',

    # Within standing-of.
    'tui.standing-of.is-broken-its-test' =>
        '✕ {name} is broken: its test failed. Next: make it pass, then press 0.',

    # Within standing-of.
    'tui.standing-of.could-not-be-checked' =>
        '? {name} could not be checked: its test did not run to the end.',

    # Within standing-of.
    'tui.standing-of.has-a-test-that' =>
        '◇ {name} has a test that has not run yet. Press 0 to run it.',

    # Within standing-of.
    'tui.standing-of.has-no-test-yet' =>
        '◇ {name} has no test yet, so nothing shows it held.',

    'tui.running-its-test' =>
        'running every test',

    # Every promise held: just now, after a run, or as the last run left them.
    'tui.all-held.by-its-test-just' =>
        'by its test just now',

    # Within all-held.
    'tui.all-held.by-their-tests-just' =>
        'by their tests just now',

    # Within all-held.
    'tui.all-held.when-its-test-last' =>
        'when its test last ran',

    # Within all-held.
    'tui.all-held.when-their-tests-last' =>
        'when their tests last ran',

    # Within all-held.
    'tui.all-held.held-and-the-foundation' =>
        '◆ Held {when}, and the foundation word for word.',

    # Within all-held.
    'tui.all-held.all-held-and-the' =>
        '◆ All {n} held {when}, and the foundation word for word.',

    # The keys, said once in full, for ?.
    'tui.keys-explained.move-the-lens-to' =>
        '↑ ↓        move the lens to another promise',

    # Within keys-explained().
    'tui.keys-explained.to-choose-is-always' =>
        '0 to 4     choose; 0 is always the main thing to do',

    # Within keys-explained().
    'tui.keys-explained.enter-do-what-is' =>
        'enter      do what is chosen',

    # Within keys-explained().
    'tui.keys-explained.type-a-choice-s' =>
        '/          type a choice\'s word instead: /test, /log',

    # Within keys-explained().
    'tui.keys-explained.esc-go-back-on' =>
        'esc        go back; on the home screen, leave iz4',

    # Within keys-explained().
    'tui.keys-explained.these-keys' =>
        '?          these keys',

;

sub tui-in-english(--> Hash) is export { %in-english }
