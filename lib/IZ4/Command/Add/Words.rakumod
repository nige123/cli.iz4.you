# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 add` says: which sentence is said, and what goes in
# it.  The sentences themselves are in lib/IZ4/Words/EN/Add.rakumod, each
# under a key that begins 'add.', so they can be read, rewritten and
# translated as writing.
unit module IZ4::Command::Add::Words;

use IZ4::CLI::Talk;
use IZ4::Words;

# ------------------------------------------------------------ once it is added

sub added(Str $id, Bool :$established --> Str) is export {
    phrase('add.added', id => $id, established-or-exploring => $established ?? 'established' !! 'exploring');
}

sub how-it-is-held(Bool :$established --> Str) is export {
    $established ?? phrase('add.how-it-is-held.a-change-to-its')
                 !! phrase('add.how-it-is-held.anyone-may-change-its');
}

# ------------------------------------------------------------ not added, and why

#| What the coach would say about a candidate of each kind.
sub not-an-invariant(Str $kind, $signal --> Str) is export {
    given $kind {
        when 'implementation' { phrase('add.not-an-invariant.that-sounds-like-an', signal => $signal) }
        when 'mechanism'      { phrase('add.not-an-invariant.sounds-like-how-it', signal => $signal) }
        when 'requirement'    { phrase('add.not-an-invariant.that-reads-like-a', signal => $signal) }
        when 'task'           { phrase('add.not-an-invariant.that-reads-like-work') }
        default               { Str }
    }
}

# ------------------------------------------------------------ from elsewhere

sub holds-no-promise-named(Str $label, Str $which, @offered --> Str) is export {
    phrase('add.holds-no-promise-named', label => $label, which => $which, offered => @offered.map(*.<short>).join(', ') || 'none');
}

sub promises-in(Int $count, Str $label --> Str) is export { phrase('add.promises-in', n => $count, :$label) }

#| The starter packs, by the word a person types and the name they are read out by.
sub pack-name() is export { %(
    saas        => phrase('add.pack-name.the-saas-essentials-pack'),
    sovereignty => phrase('add.pack-name.the-human-sovereignty-pack'),
) }
