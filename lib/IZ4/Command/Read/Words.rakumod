# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the reading commands say (foundation, log, diff), in their own words.
# The sentences live here, apart from the logic that chooses them:
# lib/IZ4/Command/Read.rakumod reads the IZ4 and decides which one is said.
# A sentence with something in it is a sub named for the moment it is
# said; a sentence that never changes is a constant.
unit module IZ4::Command::Read::Words;

# ------------------------------------------------------------ the foundation

constant THE-WORDS-EVERY-IZ4-CARRIES is export = 'the words every IZ4 carries';
constant THE-FOUNDATION              is export = 'The foundation:';
constant INVARIANT-ZERO-IS           is export = 'Invariant Zero: the foundation of the foundation';

sub the-foundation-digest(Str $digest --> Str) is export {
    "(sha256 of the foundation text: $digest; every IZ4 carries it word for word, and no project can change it)";
}

#| What 'iz4 foundation restore' did, for each thing it can do.
sub restored(Str $what, Str $name --> Str) is export {
    given $what {
        when 'unchanged' { "  · $name: the foundation is already there, word for word" }
        when 'written'   { "  ✓ $name: wrote the foundation after IS FOR WHO?" }
        when 'replaced'  { "  ✓ $name: replaced the foundation with its current words" }
        when 'tidied'    { "  ✓ $name: the foundation was right; the comments around it are brought up to date" }
    }
}

sub now-it-is(Str $status --> Str) is export { "    now: $status" }

constant THE-FOUNDATION-HOLDS is export = 'The foundation holds, word for word.';

# ------------------------------------------------------------ log, diff

constant THE-HISTORY  is export = 'the history of the IZ4';
constant WHAT-CHANGED is export = 'what changed in the IZ4';
constant AT-MOST-TWO  is export = 'diff takes at most two revisions';

sub not-a-revision(@args --> Str) is export {
    "{@args.map({ "'$_'" }).join(' or ')} is not a revision here; 'iz4 log' lists the IZ4's";
}
