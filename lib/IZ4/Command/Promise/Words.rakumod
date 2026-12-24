# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `when`, `protects`, `establish`, `explore` and `withdraw`
# say: which sentence is said, and what goes in it.  The sentences
# themselves are in lib/IZ4/Words/EN/Promise.rakumod, each under a key
# that begins 'promise.', so they can be read, rewritten and translated as
# writing.
unit module IZ4::Command::Promise::Words;

use IZ4::Words;

# ------------------------------------------------------------ establish, explore

sub already(Str $id, Str $stage --> Str) is export { phrase('promise.already', id => $id, stage => $stage) }

sub what-established-means() is export { (
    phrase('promise.what-established-means.from-now-on-a'),
    phrase('promise.what-established-means.its-card-says-so'),
) }

sub what-exploring-means() is export { (
    phrase('promise.what-exploring-means.its-words-may-change'),
    phrase('promise.what-exploring-means.asking-less-of-an'),
) }

sub those-exploring(@ids --> Str) is export {
    phrase('promise.those-exploring', ids => @ids.join(', '));
}

sub those-established(@ids --> Str) is export {
    phrase('promise.those-established', ids => @ids.join(', '));
}

#| How a project's promises stand, in a few words.
sub how-they-stand(Int $established, Int $exploring --> Str) is export {
    my $own = $established + $exploring;
    return phrase('promise.how-they-stand.no-promises-of-its') unless $own;
    return phrase('promise.how-they-stand.its-one-promise') ~ ($established ?? 'established' !! 'exploring') if $own == 1;
    return phrase('promise.how-they-stand.all-established', own => $own) if $established == $own;
    return phrase('promise.how-they-stand.all-exploring', own => $own)   if $exploring == $own;
    phrase('promise.how-they-stand.established-exploring', established => $established, exploring => $exploring);
}

# ------------------------------------------------------------ withdraw

sub withdraw-it(Str $id, Int $tests --> Str) is export {
    my $and-its-tests = $tests ?? " and remove {$tests == 1 ?? 'that test' !! "those $tests tests"}" !! '';
    phrase('promise.withdraw-it', id => $id, and-its-tests => $and-its-tests);
}

sub it-stays(Str $id, Int $tests --> Str) is export { phrase('promise.it-stays.promise-stays', id => $id) ~ ($tests ?? phrase('promise.it-stays.and-so-do-its') !! '.') }

sub tests-removed(Int $gone --> Str) is export {
    phrase('promise.tests-removed', n => $gone);
}

sub left-shared(Str $file, @also --> Str) is export { phrase('promise.left-shared', file => $file, also => @also.join(', ')) }

sub take-it-out-of(Str $file, Str $id, @also --> Str) is export {
    phrase('promise.take-it-out-of', id => $id, file => $file, also => @also.join(', '));
}

# ------------------------------------------------------------ what comes next

sub after-establishing() is export { (
    'test'   => phrase('promise.after-establishing.writes-the-test-that'),
    'status' => phrase('promise.after-establishing.where-everything-stands'),
) }
