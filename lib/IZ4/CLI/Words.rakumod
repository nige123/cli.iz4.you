# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what the shared parts say: naming a promise, running a command,
# asking a person, finding the repository: which sentence is said, and
# what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/CLI.rakumod, each under a key that begins 'cli.', so
# they can be read, rewritten and translated as writing.
unit module IZ4::CLI::Words;

use IZ4::Words;

# ------------------------------------------------------------ naming a promise

sub name-it($for --> List) is export {
    (phrase('cli.name-it.name-a-few-lower', for => $for),
     phrase('cli.name-it.the-name-is-how'));
}

sub could-be-any-of($which, @names --> Str) is export {
    phrase('cli.could-be-any-of', which => $which, names => @names.join(', '));
}

# ------------------------------------------------------------ running a command

#| Why there is no driver, for each way getting one can go wrong.
sub why-no-driver($state, $note --> Str) is export {
    my $why = do given $state {
        when 'failed'  { phrase('cli.why-no-driver.could-not-be-installed', note => $note) }
        when 'too-old' { "$note" }
        default        { phrase('cli.why-no-driver.was-left-alone', note => $note) }
    };
    phrase('cli.why-no-driver.so-agent-enforcement-could', why => $why);
}
