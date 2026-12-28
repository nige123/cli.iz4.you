# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 suggest` says, and how each pack is introduced: which
# sentence is said, and what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Suggest.rakumod, each under a key that begins
# 'suggest.', so they can be read, rewritten and translated as writing.
unit module IZ4::Command::Suggest::Words;

use IZ4::CLI::Talk;
use IZ4::Words;

# ------------------------------------------------------------ a starter pack

#| How each pack is introduced and closed, by the word a person types.
sub pack-words() is export { %(
    saas        => %( intro   => phrase('suggest.pack-words.seven-promises-most-software'),
                      closing => phrase('suggest.pack-words.a-promise-you-keep') ),
    sovereignty => %( intro   => phrase('suggest.pack-words.four-promises-for-software'),
                      closing => phrase('suggest.pack-words.a-promise-you-keep-2') ),
) }

sub when-then(%card --> Str)                is export { phrase('suggest.when-then', card => %card<when>, card-always => %card<always>) }
sub it-protects(%card --> Str)              is export { phrase('suggest.it-protects', card => %card<protects>) }

# ------------------------------------------------------------ what an agent found

sub found-so-many(Int $strong, Int $possible --> Str) is export {
    phrase('suggest.found-so-many', strong => $strong, strong-b => s-for($strong), possible => $possible, possible-b => s-for($possible));
}

sub left-out(Int $left-out, $example --> Str) is export {
    phrase('suggest.left-out', left-out => $left-out, example => $example);
}

sub only-you-can-say(Str $question --> Str) is export { phrase('suggest.only-you-can-say', question => $question) }

sub nothing-was-added(Bool :$there-is-an-iz4 --> Str) is export {
    $there-is-an-iz4
        ?? phrase('suggest.nothing-was-added.nothing-was-added-review')
        !! phrase('suggest.nothing-was-added.nothing-was-added-run');
}

#| The line above a draft: where it is in the queue, and how sure the
#| agent was of it.
sub draft-heading(Str $kind, Int $at, Int $of --> Str) is export {
    $kind eq 'strong'
        ?? phrase('suggest.draft-heading.strong',   :$at, :$of)
        !! phrase('suggest.draft-heading.possible', :$at, :$of);
}

sub how-it-went(Int $added, Int $left-out, Int $not-reached --> Str) is export {
    phrase('suggest.how-it-went', added => $added, left-out => $left-out, not-reached => $not-reached);
}
