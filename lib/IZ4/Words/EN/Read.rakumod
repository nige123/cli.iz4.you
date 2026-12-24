# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Read;

# What iz4 says under the key 'read.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'read.the-words-every-iz4-carries' =>
        'the words every IZ4 carries',

    'read.the-foundation' =>
        'The foundation:',

    'read.invariant-zero-is' =>
        'Invariant Zero: the foundation of the foundation',

    'read.the-foundation-digest' =>
        '(sha256 of the foundation text: {digest}; every IZ4 carries it word for word, and no project can change it)',

    'read.now-it-is' =>
        '    now: {status}',

    'read.the-foundation-holds' =>
        'The foundation holds, word for word.',

    'read.the-history' =>
        'the history of the IZ4',

    'read.what-changed' =>
        'what changed in the IZ4',

    'read.at-most-two' =>
        'diff takes at most two revisions',

    # What 'iz4 foundation restore' did, for each thing it can do.
    'read.restored.the-foundation-is-already' =>
        '  · {name}: the foundation is already there, word for word',

    # Within restored.
    'read.restored.wrote-the-foundation-after' =>
        '  ✓ {name}: wrote the foundation after IS FOR WHO?',

    # Within restored.
    'read.restored.replaced-the-foundation-with' =>
        '  ✓ {name}: replaced the foundation with its current words',

    # Within restored.
    'read.restored.the-foundation-was-right' =>
        '  ✓ {name}: the foundation was right; the comments around it are brought up to date',

;

sub read-in-english(--> Hash) is export { %in-english }
