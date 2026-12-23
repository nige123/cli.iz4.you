# Copyright Nige Ltd. Author: Nigel Hamilton.
# What a person hears while they shape one promise (when, protects,
# establish, explore, withdraw), in its own words.  The sentences live here,
# apart from the logic that chooses them: lib/IZ4/Command/Promise.rakumod
# does the work and decides which one is said.  A sentence with something
# in it is a sub named for the moment it is said; a sentence that never
# changes is a constant.
unit module IZ4::Command::Promise::Words;

# ------------------------------------------------------------ when, protects

sub now-applies-when(Str $id, Str $text --> Str) is export { "  ✓ $id now applies when: $text" }
sub now-protects(Str $id, Str $text --> Str)     is export { "  ✓ PROMISE $id now protects: $text" }

constant PROTECTS-NEEDS-TWO is export =
    "iz4 protects needs a promise's name and whose what it protects: iz4 protects owner-adjusted 'a customer\'s money'";
constant RESTATES-ALWAYS    is export =
    "that restates ALWAYS. What must not be defeated: which person, and what of theirs?\n(--replace sets it anyway)";

sub no-such-invariant(Str $which, Str $file --> Str) is export {
    "no invariant '$which' in $file; 'iz4 invariants --brief' lists the names";
}

# ------------------------------------------------------------ establish, explore

sub already(Str $id, Str $stage --> Str) is export { "$id is already $stage" }
sub is-established(Str $id --> Str)      is export { "$id is established" }
sub is-exploring(Str $id --> Str)        is export { "$id is exploring" }

constant WHAT-ESTABLISHED-MEANS is export = (
    'From now on a change to its words waits for your signed yes, and a failing linked test holds the commit.',
    'Its card says so: CHANGES REQUIRE signed human approval for the exact change; CHECKED WITH linked tests; failures block commit.',
);

constant WHAT-EXPLORING-MEANS is export = (
    'Its words may change without approval while it settles, and a failing linked test warns rather than holds. The promise as written still applies.',
    'Asking less of an invariant is itself a change: commit it, and the gate asks you once.',
);

sub those-exploring(@ids --> Str) is export {
    "Exploring, so a change to its words waits for nobody and a failing linked test warns: {@ids.join(', ')}.";
}

sub those-established(@ids --> Str) is export {
    "Established, so a change waits for your signed yes and a failing linked test holds the commit: {@ids.join(', ')}.";
}

#| How a project's promises stand, in a few words.
sub how-they-stand(Int $established, Int $exploring --> Str) is export {
    my $own = $established + $exploring;
    return 'no promises of its own yet' unless $own;
    return 'its one promise ' ~ ($established ?? 'established' !! 'exploring') if $own == 1;
    return "all $own established" if $established == $own;
    return "all $own exploring"   if $exploring == $own;
    "$established established, $exploring exploring";
}

# ------------------------------------------------------------ withdraw

constant WITHDRAWING-NEEDS-A-PERSON is export =
    'withdrawing an invariant needs a person: run this on a terminal (a script passes --force)';
constant ITS-TESTS-GO-WITH-IT is export =
    'Its tests go with it: a test for an invariant that is gone protects nothing. Git keeps these too:';

sub withdrew(Str $id, Str $file, Str $text --> Str) is export { "  ✓ Withdrew PROMISE $id from $file: $text" }

sub retires-the-name(Str $id, Str $file --> Str) is export {
    "Withdrawing retires the name $id for good (never reused) and takes the words out of $file; Git keeps them.";
}

sub withdraw-it(Str $id, Int $tests --> Str) is export {
    my $and-its-tests = $tests ?? " and remove {$tests == 1 ?? 'that test' !! "those $tests tests"}" !! '';
    "Withdraw PROMISE {$id}{$and-its-tests}? [y/N] ";
}

sub it-stays(Str $id, Int $tests --> Str) is export { "PROMISE $id stays" ~ ($tests ?? ', and so do its tests.' !! '.') }

sub tests-removed(Int $gone --> Str) is export {
    "  Removed {$gone == 1 ?? 'the test' !! "the $gone tests"} that existed only for it:";
}

sub left-shared(Str $file, @also --> Str) is export { "  Left $file: it also names {@also.join(', ')}." }
sub left-unsaved(Str $file --> Str)       is export { "  Left $file: Git does not hold it as it is, so removing it would lose it for good." }

sub take-it-out-of(Str $file, Str $id, @also --> Str) is export {
    "take what was about $id out of $file; the rest of it still protects {@also.join(', ')}";
}

sub delete-it-yourself(Str $file, Str $id --> Str) is export { "delete $file yourself if it was only for $id, or commit it first" }

sub re-home(Str $file, Str $id --> Str) is export {
    "delete or re-home $file: it was only for $id (kept because of --keep-tests)";
}

sub commit-the-withdrawal(Str $id --> Str) is export {
    "git add -A && git commit -m 'Withdraw $id: ...'  (say why, so the history explains it)";
}

# ------------------------------------------------------------ what comes next

constant AFTER-ESTABLISHING is export = (
    'test'   => 'writes the test that is missing, if any',
    'status' => 'where everything stands',
);

constant WHEN-ITS-WORDS-ARE-AGREED is export = 'when its words are agreed';
constant WHEN-A-PROMISE-IS-AGREED  is export = 'when a promise is agreed';
constant TO-LET-ONE-MOVE           is export = 'to let one move again while it settles';
constant WHERE-EVERYTHING-STANDS   is export = 'where everything stands';
