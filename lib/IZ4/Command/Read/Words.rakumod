# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 foundation`, `iz4 log` and `iz4 diff` say: which
# sentence is said, and what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Read.rakumod, each under a key that begins 'read.', so
# they can be read, rewritten and translated as writing.
unit module IZ4::Command::Read::Words;

use IZ4::Words;

# ------------------------------------------------------------ the foundation

#| What 'iz4 foundation restore' did, for each thing it can do.
sub restored(Str $what, Str $name --> Str) is export {
    given $what {
        when 'unchanged' { phrase('read.restored.the-foundation-is-already', name => $name) }
        when 'written'   { phrase('read.restored.wrote-the-foundation-after', name => $name) }
        when 'replaced'  { phrase('read.restored.replaced-the-foundation-with', name => $name) }
        when 'tidied'    { phrase('read.restored.the-foundation-was-right', name => $name) }
    }
}

# ------------------------------------------------------------ log, diff

sub not-a-revision(@args --> Str) is export {
    "{@args.map({ "'$_'" }).join(' or ')} is not a revision here; 'iz4 log' lists the IZ4's";
}
