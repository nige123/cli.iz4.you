# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::TUIAsking;

# What iz4 says under the key 'tui-asking.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'tui-asking.a-new-promise' =>
        'a new promise',

    'tui-asking.thinking' =>
        '...',

    'tui-asking.keys-asking' =>
        '[enter] answer   [esc] leave it out   the words are yours: iz4 only asks',

    'tui-asking.name-it-question' =>
        'Name it: a few lower-case words joined by hyphens, like refund-paid.',

    'tui-asking.name-it-why' =>
        'The name is how people, tests and tools refer to it, and it never changes.',

    'tui-asking.stage-of-n' =>
        '{k} of {n}',

    # What the home screen says once the asking is over.
    'tui-asking.promise-added' =>
        '✓ {name} is added, exploring. Press 0 to give it a test.',

    'tui-asking.nothing-added-here' =>
        'Nothing was added. Your IZ4 is as it was.',

    'tui-asking.not-for-the-iz4' =>
        '◇ Nothing was added: it belongs in {where}, not the IZ4.',

    'tui-asking.left-for-you' =>
        '◇ Nothing was added: {why}',

    'tui-asking.the-asking-stopped' =>
        '? The asking stopped: {why}. Nothing was added.',

    # The stages of a promise, in the order the card holds them, as the
    # screen's top rows name them.
    'tui-asking.stages.when-it-applies' =>
        'when it applies',

    # Within stages().
    'tui-asking.stages.what-must-stay-true' =>
        'what must stay true there',

    # Within stages().
    'tui-asking.stages.whose-what-it-keeps' =>
        'whose what it keeps',

;

sub tui-asking-in-english(--> Hash) is export { %in-english }
