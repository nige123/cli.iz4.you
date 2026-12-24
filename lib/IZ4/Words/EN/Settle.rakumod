# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Settle;

# What iz4 says under the key 'settle.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'settle.they-disagree' =>
        'The software and the IZ4 disagree about {id}.',

    'settle.it-fails' =>
        '✗ {file} fails',

    'settle.s-i-or-w' =>
        '[s/i/w] ',

    'settle.type-s-i-or-w' =>
        'Type s, i or w.',

    'settle.no-answer' =>
        'No answer, so nothing changed.',

    'settle.you-kept' =>
        '✓ You kept {id}. The promise stands; the software has to catch up.',

    'settle.fix-it' =>
        '  Fix it and commit again: {file} will say when it holds.',

    'settle.removed' =>
        'Removed {file}.',

    'settle.it-could-say' =>
        'It could say:',

    'settle.enter-keeps-that' =>
        'Enter keeps that; or type the words you mean.' ~ "\n" ~ '> ',

    'settle.what-should-it-say' =>
        'What should it say now?' ~ "\n" ~ '> ',

    'settle.no-words' =>
        'No words, so nothing changed.',

    'settle.now-says' =>
        '✓ {id} now says: {words}',

    'settle.asking-what-is-true' =>
        'Asking {agent} what is true of the software now ...',

    'settle.take-out-the-old-test' =>
        '{file} checks the old words. Take it out, so a new one can be written (\'iz4 test\')? [Y/n] ',

    'settle.it-stands-for-the-foundation' =>
        '{check} fails, and it stands for the foundation ({check-b}): that part is the software\'s to put right.',

    'settle.which-is-right.which-is-right' =>
        'Which is right?',

    # Within settle-which-is-right().
    'settle.which-is-right.s-the-promise-the' =>
        '  s  the promise: the software should keep it, and I will fix the software',

    # Within settle-which-is-right().
    'settle.which-is-right.i-the-software-bring' =>
        '  i  the software: bring the promise up to date',

    # Within settle-which-is-right().
    'settle.which-is-right.w-neither-needs-it' =>
        '  w  neither needs it any more: withdraw the promise',

    'settle.withdrawn' =>
        '✓ {id} is withdrawn; its name is retired, and Git keeps its words.',

;

sub settle-in-english(--> Hash) is export { %in-english }
