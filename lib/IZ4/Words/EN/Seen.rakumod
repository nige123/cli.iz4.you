# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Seen;

# What iz4 says under the key 'seen.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'seen.not-yet-seen' =>
        'exploring changes not yet seen',

    'seen.awareness-only' =>
        'seen records awareness, never approval',

    'seen.all-are-seen' =>
        'Every exploring change has been seen.',

    'seen.when-agreed' =>
        'when a promise is agreed',

    'seen.seen-or-not' =>
        '  Seen? [y/n/q] ',

    'seen.it-takes-a-person' =>
        'at a terminal: marking these takes a person; nothing was marked',

    'seen.seen-so-many' =>
        'Seen {marked}, left {left}. Seeing a change records that you know, not that it is agreed.',

;

sub seen-in-english(--> Hash) is export { %in-english }
