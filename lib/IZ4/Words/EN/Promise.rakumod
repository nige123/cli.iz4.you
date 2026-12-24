# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Promise;

# What iz4 says under the key 'promise.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'promise.now-applies-when' =>
        '  ✓ {id} now applies when: {text}',

    'promise.now-protects' =>
        '  ✓ PROMISE {id} now protects: {text}',

    'promise.protects-needs-two' =>
        'iz4 protects needs a promise\'s name and whose what it protects: iz4 protects owner-adjusted \'a customer\'s money\'',

    'promise.restates-always' =>
        'that restates ALWAYS. What must not be defeated: which person, and what of theirs?' ~ "\n" ~ '(--replace sets it anyway)',

    'promise.no-such-invariant' =>
        'no invariant \'{which}\' in {file}; \'iz4 invariants --brief\' lists the names',

    'promise.is-established' =>
        '{id} is established',

    'promise.is-exploring' =>
        '{id} is exploring',

    'promise.withdrawing-needs-a-person' =>
        'withdrawing an invariant needs a person: run this on a terminal (a script passes --force)',

    'promise.its-tests-go-with-it' =>
        'Its tests go with it: a test for an invariant that is gone protects nothing. Git keeps these too:',

    'promise.withdrew' =>
        '  ✓ Withdrew PROMISE {id} from {file}: {text}',

    'promise.retires-the-name' =>
        'Withdrawing retires the name {id} for good (never reused) and takes the words out of {file}; Git keeps them.',

    'promise.left-unsaved' =>
        '  Left {file}: Git does not hold it as it is, so removing it would lose it for good.',

    'promise.delete-it-yourself' =>
        'delete {file} yourself if it was only for {id}, or commit it first',

    'promise.re-home' =>
        'delete or re-home {file}: it was only for {id} (kept because of --keep-tests)',

    'promise.commit-the-withdrawal' =>
        'git add -A && git commit -m \'Withdraw {id}: ...\'  (say why, so the history explains it)',

    'promise.when-its-words-are-agreed' =>
        'when its words are agreed',

    'promise.when-a-promise-is-agreed' =>
        'when a promise is agreed',

    'promise.to-let-one-move' =>
        'to let one move again while it settles',

    'promise.where-everything-stands' =>
        'where everything stands',

    'promise.already' =>
        '{id} is already {stage}',

    'promise.what-established-means.from-now-on-a' =>
        'From now on a change to its words waits for your signed yes, and a failing linked test holds the commit.',

    # Within what-established-means().
    'promise.what-established-means.its-card-says-so' =>
        'Its card says so: CHANGES REQUIRE signed human approval for the exact change; CHECKED WITH linked tests; failures block commit.',

    'promise.what-exploring-means.its-words-may-change' =>
        'Its words may change without approval while it settles, and a failing linked test warns rather than holds. The promise as written still applies.',

    # Within what-exploring-means().
    'promise.what-exploring-means.asking-less-of-an' =>
        'Asking less of an invariant is itself a change: commit it, and the gate asks you once.',

    'promise.those-exploring' =>
        'Exploring, so a change to its words waits for nobody and a failing linked test warns: {ids}.',

    'promise.those-established' =>
        'Established, so a change waits for your signed yes and a failing linked test holds the commit: {ids}.',

    # How a project's promises stand, in a few words.
    'promise.how-they-stand.no-promises-of-its' =>
        'no promises of its own yet',

    # Within how-they-stand.
    'promise.how-they-stand.its-one-promise' =>
        'its one promise ',

    # Within how-they-stand.
    'promise.how-they-stand.all-established' =>
        'all {own} established',

    # Within how-they-stand.
    'promise.how-they-stand.all-exploring' =>
        'all {own} exploring',

    # Within how-they-stand.
    'promise.how-they-stand.established-exploring' =>
        '{established} established, {exploring} exploring',

    'promise.withdraw-it' =>
        'Withdraw PROMISE {id}{and-its-tests}? [y/N] ',

    'promise.it-stays.promise-stays' =>
        'PROMISE {id} stays',

    # Within it-stays.
    'promise.it-stays.and-so-do-its' =>
        ', and so do its tests.',

    'promise.left-shared' =>
        '  Left {file}: it also names {also}.',

    'promise.take-it-out-of' =>
        'take what was about {id} out of {file}; the rest of it still protects {also}',

    'promise.after-establishing.writes-the-test-that' =>
        'writes the test that is missing, if any',

    # Within after-establishing().
    'promise.after-establishing.where-everything-stands' =>
        'where everything stands',

    # Withdrawing a promise took away the tests that stood only for it.
    'promise.tests-removed' => %(
        one   => '  Removed the test that existed only for it:',
        other => '  Removed the {n} tests that existed only for it:',
    ),

;

sub promise-in-english(--> Hash) is export { %in-english }
