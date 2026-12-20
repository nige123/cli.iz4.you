# What the gate says, in its own words: each change it finds in an IZ4
# and its tests, how each test went, where an approval stands, and the
# next steps.  These are the words of the iz4-gate/1 document a driver or
# CI job reads, so each must keep its exact bytes.  The sentences live
# here, apart from the logic that chooses them: lib/IZ4/Gate.rakumod.
# What 'iz4 gate' prints around them is lib/IZ4/Command/Gate/Words.rakumod.
#
# Anything the gate knows (the foundation's names, a digest, a limit)
# comes in as an argument, so this module uses nothing of iz4's own.
unit module IZ4::Gate::Words;

# ------------------------------------------------------------ the trees

sub the-index-cannot-be-a-tree($why --> Str)       is export { "the index cannot be written as a tree ($why)" }
sub not-a-revision-here($which, $ref --> Str)      is export { "$which '$ref' is not a revision in this repository" }
sub cannot-read-tree($tree, $why --> Str)          is export { "cannot read tree $tree: $why" }
sub cannot-list-tree($tree, $why --> Str)          is export { "cannot list tree $tree: $why" }
sub cannot-check-out-tests-of($tree, $why --> Str) is export { "cannot check out test files of $tree: $why" }
sub cannot-check-out($tree, $why --> Str)          is export { "cannot check out tree $tree: $why" }

constant NO-GIT               is export = 'git is not installed or cannot be run';
constant UNMERGED-ENTRIES     is export = 'unmerged entries?';
constant NOTHING-COMMITS-HERE is export = 'no IZ4 in either tree: nothing is committed to here';

#| The unstaged paths, as a person reads them: some named, the rest counted.
sub not-staged(@named, $more, $all --> Str) is export {
    my $names = $more ?? @named.join(', ') ~ " and $more more"
             !! @named == 1 ?? @named[0]
             !! @named[0 ..^ *-1].join(', ') ~ " and {@named.tail}";
    $names ~ ($all == 1 ?? ' has' !! ' have') ~ ' changes that are not staged';
}

# ------------------------------------------------------------ what changed in the IZ4

constant THE-IZ4-IS-GONE is export = 'the IZ4 is gone from the candidate tree';
constant IT-HAS-NO-NAME  is export = 'it has no name yet';

constant BACK-TO-AN-EARLIER-FORM is export
    = 'the candidate goes back to an earlier form; the base states each promise as a card '
    ~ '(WHEN, ALWAYS, PROTECTS, CHANGES REQUIRE, CHECKED WITH), and a file only moves forward';

constant THE-MOVE-TO-CARDS      is export = 'The IZ4 moves to promise cards: WHEN, ALWAYS, PROTECTS, CHANGES REQUIRE and CHECKED WITH';
constant AN-UNREAD-EARLIER-FORM is export = 'an earlier form, which this iz4 does not read';
constant EVERY-PROMISE-IS-NEW   is export = 'so every promise below shows as added: compare them with the file in the base, as this iz4 cannot';

sub as-foundation-cards(@ids, $digest --> Str) is export { "{@ids.join(', ')} as FOUNDATION cards (sha256 $digest)" }

sub a-retired-name($id --> Str) is export {
    "PROMISE $id was withdrawn before; a retired name is never given to a different invariant";
}

sub the-same-words-as($twin --> Str) is export {
    "the same words as $twin, which this change removes: a new name is a new commitment, not a rename";
}

constant ASKS-LESS is export = 'it asks less of a change than it did: this waits for a yes, as any change to it does';
constant ASKS-MORE is export = 'it asks more of a change than it did, and from now on a failing linked test holds the commit';

# ------------------------------------------------------------ what changed in its tests

sub its-test-is-gone($id, $state --> Str)  is export { "PROMISE $id had a test naming it; the candidate has $state" }
sub no-longer-names($file, $id --> Str)    is export { "$file no longer names $id, or is gone" }
sub gained-a-skip($file, $line --> Str)    is export { "$file gained a line that looks like a skip: $line" }
sub only-gained-checks($file --> Str)      is export { "$file gained checks and kept every one it had; they run below" }
sub only-comments-or-layout($file --> Str) is export { "$file changed in comments or layout only; its check runs below" }

sub its-assertions-changed($file, $id --> Str) is export {
    "the assertions in $file changed; whether it still protects $id is for a person to say";
}

# ------------------------------------------------------------ how a test went

sub no-runner-for($language --> Str) is export {
    "no runner known for $language tests; set IZ4_CHECK_CMD, e.g. 'npm test -- \{file\}'";
}

sub could-not-run($command, $why --> Str) is export { "could not run $command: $why" }
sub no-result-within($seconds --> Str)    is export { "no result within {$seconds}s" }

#| A test whose environment is incomplete; how-to-let-it-run knows it by
#| its start.
constant COULD-NOT-RUN-IT is export = 'could not run: ';
sub a-dependency-is-missing($missing --> Str) is export {
    COULD-NOT-RUN-IT ~ "$missing - install the project's dependencies where the gate runs";
}

constant FAILED-BESIDE-THE-OTHERS is export
    = "failed beside the other tests, passed alone: the tests collide when run together; 'git config iz4.jobs 1' runs them one at a time";

sub failing-while-exploring(@files --> Str) is export {
    "{+@files} protecting test{+@files == 1 ?? '' !! 's'} failing ({@files.join(', ')}): reported, not held, "
        ~ "while {@files == 1 ?? 'the promise is' !! 'the promises are'} still exploring";
}

sub checks-not-run($skipped --> Str) is export {
    "checks were not run (--no-checks): $skipped invariant{$skipped == 1 ?? ' has' !! 's have'} "
        ~ "a test naming {$skipped == 1 ?? 'it' !! 'them'}, unassessed here";
}

# ------------------------------------------------------------ the proposal, as a person reads it

sub promise-shown($id --> Str) is export { !$id.defined ?? 'PROMISE (unnamed)' !! "PROMISE $id" }

constant IS-FOR-WHAT-CHANGES      is export = 'IS FOR WHAT changes';
constant IS-FOR-WHO-CHANGES       is export = 'IS FOR WHO changes';
constant THE-IZ4-IS-REMOVED       is export = 'The IZ4 is removed: every commitment with it';
constant NOTHING-BEFORE           is export = '(none)';
constant NO-PROJECT-CAN-CHANGE-IT is export
    = '  The foundation is the same in every IZ4; no project approval can change it (binding.iz4.you)';

sub before-line($was --> Str)                    is export { "  before: $was" }
sub after-line($now --> Str)                     is export { "  after:  $now" }
sub what-it-requires-changes($promise --> Str)   is export { "$promise: what a change to it requires changes" }
sub removed-line($promise, $was --> Str)         is export { "$promise removed: $was" }
sub added-line($promise, $now --> Str)           is export { "$promise added: $now" }
sub revised-line($promise --> Str)               is export { "$promise revised" }
sub to-put-right($what --> Str)                  is export { "To put right: $what" }
sub does-not-parse($why --> Str)                 is export { "To put right: the candidate IZ4 does not parse: $why" }
sub protection-line($id, $kind, $detail --> Str) is export { "Protection of $id: $kind - $detail" }

# ------------------------------------------------------------ approvals

constant SSH-KEYGEN-TO-SIGN   is export = 'ssh-keygen is needed to sign an approval and was not found';
constant SSH-KEYGEN-TO-VERIFY is export = 'ssh-keygen is needed to verify a signature and was not found';
constant NO-SIGNATURE         is export = 'the approval carries no signature';
constant GIT-COULD-NOT-STORE  is export = 'git could not store the approval';
constant NOT-AN-APPROVAL      is export = 'approval is not an iz4-approval/1 document';
constant A-DIFFERENT-PROPOSAL is export = 'approval was for a different proposal: the commitment or protection changes differ';
constant NO-APPROVAL-FOR-THIS is export = 'no approval for this candidate tree';

constant SIGNED-BUT-NOT-CHECKED is export
    = 'signed, but no allowed-signers file was given (--approvers or IZ4_APPROVERS), so the signature was not checked';

sub could-not-sign($why --> Str)            is export { "ssh-keygen could not sign: $why" }
sub does-not-verify($who, $why --> Str)     is export { "signature does not verify for $who: $why" }
sub git-could-not-write($ref, $why --> Str) is export { "git could not write $ref: $why" }
sub approval-not-found($file --> Str)       is export { "approval file $file not found" }
sub approval-not-text($file --> Str)        is export { "approval file $file is not readable text" }
sub approval-lacks($key --> Str)            is export { "approval lacks $key" }
sub for-another-repository($repo --> Str)   is export { "approval is for another repository ($repo)" }

sub for-another-base($was, $now --> Str) is export {
    "approval was for base $was, this base is $now: rebased or merged, so agree again";
}

sub for-another-tree($was, $now --> Str) is export {
    "approval was for tree $was, the candidate is $now: the tree changed after approval";
}

sub a-terminal-approval-under-enforce($who --> Str) is export {
    "a terminal approval by $who is not accepted under --enforce: an acceptance boundary needs an approval signed by an allowed signer";
}

# ------------------------------------------------------------ the next steps

constant A-NAME-NEVER-USED  is export = 'give the invariant a name the file has never used';
constant KEEP-THE-CARD-FORM is export = 'keep the IZ4 in the card form';
constant RUN-WITH-CHECKS    is export = 'run iz4 gate without --no-checks';

sub make-the-test-pass($file, @invariants --> Str) is export {
    "make $file pass   ({@invariants.join(', ')} is broken; the promise stands as written)";
}

sub run-it-yourself($file --> Str)          is export { "run $file yourself, or raise --timeout" }
sub install-its-dependencies($file --> Str) is export { "install the project's dependencies so $file can run" }
sub set-the-check-command($file --> Str)    is export { "set IZ4_CHECK_CMD or --check-cmd so $file can run" }

# ------------------------------------------------------------ the shared hook

sub the-shared-hook-only-holds($shared --> Str) is export {
    "the shared hook at $shared holds a commit wherever a repository has opted in; it has no advisory form.\n"
        ~ "next: iz4 gate install --enforce";
}

sub could-not-opt-in($shared, $why --> Str)     is export { "could not opt this repository in to the shared hook at $shared: $why" }
sub on-through-the-shared-hook($shared --> Str) is export { "on, through the shared hook at $shared (git config iz4.gate enforce)" }
