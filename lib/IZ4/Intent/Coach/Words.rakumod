# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what the coach asks and says while a person finds a promise;
# the same questions answer a driver: which sentence is said, and what
# goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Coach.rakumod, each under a key that begins 'coach.',
# so they can be read, rewritten and translated as writing.
unit module IZ4::Intent::Coach::Words;

use IZ4::Words;

# ------------------------------------------------------------ the questions of a card

#| The third, PROTECTS: the human interest, as whose what.
sub protects-question() is export { phrase('coach.protects-question') }

# ------------------------------------------------------------ the coach's conversation

sub what-it-protects($hint --> Str) is export {
    phrase('coach.what-it-protects.protects', protects-question => protects-question()) ~ ($hint ne '' ?? phrase('coach.what-it-protects.enter-to-use-the', hint => $hint) !! '') ~ "\n> ";
}

sub the-card-to-confirm($reach, $always, $protects --> List) is export {
    ("WHEN      $reach", "ALWAYS    $always", "PROTECTS  $protects");
}
