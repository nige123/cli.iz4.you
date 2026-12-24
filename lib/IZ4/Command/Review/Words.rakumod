# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 review` says: which sentence is said, and what goes
# in it.  The sentences themselves are in lib/IZ4/Words/EN/Review.rakumod,
# each under a key that begins 'review.', so they can be read, rewritten
# and translated as writing.
unit module IZ4::Command::Review::Words;

use IZ4::Words;

sub the-verdict(Bool :$conflicts --> Str) is export {
    $conflicts
        ?? phrase('review.the-verdict.a-conflict-is-the')
        !! phrase('review.the-verdict.no-conflict-reported-that');
}
