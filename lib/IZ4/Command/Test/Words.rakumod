# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 test` says: which sentence is said, and what goes in
# it.  The sentences themselves are in lib/IZ4/Words/EN/Test.rakumod, each
# under a key that begins 'test.', so they can be read, rewritten and
# translated as writing.
unit module IZ4::Command::Test::Words;

use IZ4::CLI::Talk;
use IZ4::Words;

# ------------------------------------------------------------ the evidence each has

sub what-the-states-mean() is export { (
    phrase('test.what-the-states-mean.named-a-reviewed-test'),
    phrase('test.what-the-states-mean.evidence-that-an-invariant'),
) }

# ------------------------------------------------------------ what to write, and in what

sub no-scaffold-for(Str $language, @languages --> Str) is export {
    phrase('test.no-scaffold-for', language => $language, languages => @languages.join(', '));
}

# ------------------------------------------------------------ what was written

sub drafted(Int $tests, Str $language, Str $took --> Str) is export {
    phrase('test.drafted', tests => counted($tests, 'test'), language => $language, took => $took);
}

sub scaffolded(Int $tests, Str $language --> Str) is export {
    phrase('test.scaffolded', tests => counted($tests, 'test'), language => $language);
}

sub already-has-a-test(@ids --> Str) is export {
    phrase('test.already-has-a-test', ids => @ids.join(', '), ending => @ids == 1 ?? 's' !! 've');
}
