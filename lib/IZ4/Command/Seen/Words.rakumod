# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 seen' says, in its own words.  The sentences live here, apart
# from the logic that chooses them: lib/IZ4/Command/Seen.rakumod marks what
# a person has seen and decides which one is said.  A sentence with
# something in it is a sub named for the moment it is said; a sentence that
# never changes is a constant.
unit module IZ4::Command::Seen::Words;

constant NOT-YET-SEEN      is export = 'exploring changes not yet seen';
constant AWARENESS-ONLY    is export = 'seen records awareness, never approval';
constant ALL-ARE-SEEN      is export = 'Every exploring change has been seen.';
constant WHEN-AGREED       is export = 'when a promise is agreed';
constant SEEN-OR-NOT       is export = '  Seen? [y/n/q] ';
constant IT-TAKES-A-PERSON is export = 'at a terminal: marking these takes a person; nothing was marked';

sub seen-so-many($marked, $left --> Str) is export {
    "Seen $marked, left $left. Seeing a change records that you know, not that it is agreed.";
}
