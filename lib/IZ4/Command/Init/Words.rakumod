# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 init` says and asks: which sentence is said, and what
# goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Init.rakumod, each under a key that begins 'init.', so
# they can be read, rewritten and translated as writing.
unit module IZ4::Command::Init::Words;

use IZ4::Words;

# ------------------------------------------------------------ the two answers

sub the-driver-is-installed(%driver --> Str) is export {
    phrase('init.the-driver-is-installed', driver => %driver<version>, driver-path => %driver<path>);
}

# ------------------------------------------------------------ the domain

sub the-domain-is-needed($guess --> Str) is export {
    phrase('init.the-domain-is-needed.iz-init-needs-the')
        ~ ($guess ?? phrase('init.the-domain-is-needed.perhaps', guess => $guess) !! '');
}

sub which-domain($guess --> Str) is export { phrase('init.which-domain') ~ ($guess ?? " [$guess]" !! '') ~ "\n> " }

# ------------------------------------------------------------ what is now in place

sub installed(Str $what, Str $how --> Str)   is export { "  ✓ $what: $how" }

# ------------------------------------------------------------ what every IZ4 carries

sub what-comes-next() is export { (
    'add'            => phrase('init.what-comes-next.one-promise-one-question'),
    'establish NAME' => phrase('init.what-comes-next.when-a-promise-is'),
    'foundation'     => phrase('init.what-comes-next.the-words-every-iz'),
) }
