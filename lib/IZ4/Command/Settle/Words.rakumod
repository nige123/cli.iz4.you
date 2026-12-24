# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what is said while a person settles a failing test: the
# software or the promise: which sentence is said, and what goes in it.
# The sentences themselves are in lib/IZ4/Words/EN/Settle.rakumod, each
# under a key that begins 'settle.', so they can be read, rewritten and
# translated as writing.
unit module IZ4::Command::Settle::Words;

use IZ4::Words;

# ------------------------------------------------------------ the question

sub it-stands-for-the-foundation(%check --> Str) is export {
    phrase('settle.it-stands-for-the-foundation', check => %check<file>, check-b => %check<invariants>.join(', '));
}

sub settle-which-is-right() is export { (
    phrase('settle.which-is-right.which-is-right'),
    phrase('settle.which-is-right.s-the-promise-the'),
    phrase('settle.which-is-right.i-the-software-bring'),
    phrase('settle.which-is-right.w-neither-needs-it'),
) }

# ------------------------------------------------------------ the three answers

sub withdrawn($id --> Str) is export { phrase('settle.withdrawn', id => $id) }
