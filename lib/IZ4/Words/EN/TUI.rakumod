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

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.choices-title.the-demo' =>
        'the demo',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.choices-title.a-first-promise' =>
        'a first promise',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.tested-choices.run-its-test-again' =>
        'Run its test again',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.tested-choices.open-its-test' =>
        'Open its test',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.tested-choices.change-its-words' =>
        'Change its words',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.tested-choices.see-its-history' =>
        'See its history',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.tested-choices.a-new-promise' =>
        'A new promise',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.broken-choices.run-it-again' =>
        'Run it again',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.broken-choices.open-the-test' =>
        'Open the test',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.broken-choices.show-what-the-test' =>
        'Show what the test said',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.broken-choices.see-what-changed' =>
        'See what changed',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.broken-choices.change-its-words' =>
        'Change its words',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.untested-choices.give-it-a-test' =>
        'Give it a test',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.untested-choices.change-its-words' =>
        'Change its words',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.untested-choices.see-its-history' =>
        'See its history',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.untested-choices.run-all-the-tests' =>
        'Run all the tests',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.untested-choices.a-new-promise' =>
        'A new promise',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.no-promise-choices.find-a-promise' =>
        'Find a promise',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.no-promise-choices.see-a-starter-pack' =>
        'See a starter pack',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.no-promise-choices.read-the-foundation' =>
        'Read the foundation',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.demo-choices.show-me-what-happens' =>
        'Show me what happens next',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.demo-choices.carry-on-with-the' =>
        'Carry on with the story',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.demo-choices.pause-the-story' =>
        'Pause the story',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.demo-choices.start-it-again' =>
        'Start it again',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.demo-choices.read-the-bakery-s' =>
        'Read the bakery\'s IZ4',

    # Said by lib/IZ4/TUI/Choices.rakumod.
    'tui.demo-choices.leave-the-demo' =>
        'Leave the demo',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.bread-is-sold' =>
        'bread is sold',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.bread-sold-today-was' =>
        'Bread sold today was baked today.',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.a-customer-s-trust' =>
        'a customer\'s trust in what they buy',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.a-cake-is-shown' =>
        'a cake is shown',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.every-allergen-in-a' =>
        'Every allergen in a cake is listed beside it.',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.a-customer-s-health' =>
        'a customer\'s health',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.an-order-is-placed' =>
        'an order is placed',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.an-order-placed-is' =>
        'An order placed is an order kept, or the customer is told why.',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.a-customer-s-plans' =>
        'a customer\'s plans',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.a-card-is-charged' =>
        'a card is charged',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.a-customer-is-charged' =>
        'A customer is charged once for an order, never twice.',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.bakery.a-customer-s-money' =>
        'a customer\'s money',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.baked.an-agent-is-changing' =>
        '10:02  an agent is changing the checkout',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.baked.it-asks-to-commit' =>
        '10:04  it asks to commit 3 files',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.baked.iz-runs-the-tests' =>
        '10:04  iz4 runs the tests of the promises they touch',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.baked.t-charge-t-failed' =>
        '10:05  t/charge.t failed: a card was charged twice',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.baked.iz-kept-the-commit' =>
        '10:05  iz4 kept the commit back, and asked a person',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.baked.charged-once-is-broken' =>
        '✕ charged-once is broken by the change. The commit waits for a person.',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.baked.the-agent-fixed-the' =>
        '10:09  the agent fixed the checkout, and asks again',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.baked.t-charge-t-passed' =>
        '10:10  t/charge.t passed: the commit went in',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.demo-iz4-text.fresh-bread-and-cakes' =>
        'Fresh bread and cakes, ordered online and collected in the shop.',

    # Said by lib/IZ4/TUI/Demo.rakumod.
    'tui.demo-iz4-text.the-bakery-s-customers' =>
        'The bakery\'s customers, and the people who bake for them.',

    # Said by lib/IZ4/TUI/Session.rakumod.
    'tui.do.your-editor' =>
        'your editor',

    # Said by lib/IZ4/TUI/Session.rakumod.
    'tui.see-if-the-change-is-read.the-change-could-not' =>
        '? The change could not be read: {read}',

    # Said by lib/IZ4/TUI/Session.rakumod.
    'tui.leave-the-walk.the-change' =>
        'the change',

    # Said by lib/IZ4/TUI/Session.rakumod.
    'tui.sign-in-the-terminal.iz-could-not-record' =>
        'iz4 could not record your yes: {value}',

    # Said by lib/IZ4/TUI/Session.rakumod.
    'tui.what-the-run-showed.its-test-did-not' =>
        'its test did not run',

    # Said by lib/IZ4/TUI/Session.rakumod.
    'tui.n-checked.tests-ran-failed' =>
        '✕ {n} tests ran: {failed} failed.',

    # Said by lib/IZ4/TUI/Session.rakumod.
    'tui.n-checked.tests-ran' =>
        '✓ {n} tests ran.',

    # Said by lib/IZ4/TUI/Session.rakumod.
    'tui.what-it-said.has-nothing-on-record' =>
        '{p} has nothing on record: press 0 to run it.' ~ "\n",

    # Said by lib/IZ4/TUI/Session.rakumod.
    'tui.what-it-said.what-said-when-it' =>
        'What {p} said when it last ran:' ~ "\n" ~ "\n",

    # Said by lib/IZ4/TUI/Session.rakumod.
    'tui.the-test.its-test' =>
        'its test',

;

sub tui-in-english(--> Hash) is export { %in-english }
