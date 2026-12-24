# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Gate;

# What iz4 says under the key 'gate.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'gate.the-index-cannot-be-a-tree' =>
        'the index cannot be written as a tree ({why})',

    'gate.not-a-revision-here' =>
        '{which} \'{ref}\' is not a revision in this repository',

    'gate.cannot-read-tree' =>
        'cannot read tree {tree}: {why}',

    'gate.cannot-list-tree' =>
        'cannot list tree {tree}: {why}',

    'gate.cannot-check-out-tests-of' =>
        'cannot check out test files of {tree}: {why}',

    'gate.cannot-check-out' =>
        'cannot check out tree {tree}: {why}',

    'gate.no-git' =>
        'git is not installed or cannot be run',

    'gate.unmerged-entries' =>
        'unmerged entries?',

    'gate.nothing-commits-here' =>
        'no IZ4 in either tree: nothing is committed to here',

    'gate.the-iz4-is-gone' =>
        'the IZ4 is gone from the candidate tree',

    'gate.it-has-no-name' =>
        'it has no name yet',

    'gate.back-to-an-earlier-form' =>
        'the candidate goes back to an earlier form; the base states each promise as a card (WHEN, ALWAYS, PROTECTS, CHANGES REQUIRE, CHECKED WITH), and a file only moves forward',

    'gate.the-move-to-cards' =>
        'The IZ4 moves to promise cards: WHEN, ALWAYS, PROTECTS, CHANGES REQUIRE and CHECKED WITH',

    'gate.an-unread-earlier-form' =>
        'an earlier form, which this iz4 does not read',

    'gate.every-promise-is-new' =>
        'so every promise below shows as added: compare them with the file in the base, as this iz4 cannot',

    'gate.a-retired-name' =>
        'PROMISE {id} was withdrawn before; a retired name is never given to a different invariant',

    'gate.the-same-words-as' =>
        'the same words as {twin}, which this change removes: a new name is a new commitment, not a rename',

    'gate.asks-less' =>
        'it asks less of a change than it did: this waits for a yes, as any change to it does',

    'gate.asks-more' =>
        'it asks more of a change than it did, and from now on a failing linked test holds the commit',

    'gate.its-test-is-gone' =>
        'PROMISE {id} had a test naming it; the candidate has {state}',

    'gate.no-longer-names' =>
        '{file} no longer names {id}, or is gone',

    'gate.gained-a-skip' =>
        '{file} gained a line that looks like a skip: {line}',

    'gate.only-gained-checks' =>
        '{file} gained checks and kept every one it had; they run below',

    'gate.only-comments-or-layout' =>
        '{file} changed in comments or layout only; its check runs below',

    'gate.its-assertions-changed' =>
        'the assertions in {file} changed; whether it still protects {id} is for a person to say',

    'gate.could-not-run' =>
        'could not run {command}: {why}',

    'gate.no-result-within' =>
        'no result within {seconds}s',

    # A test whose environment is incomplete; how-to-let-it-run knows it by
    # its start.
    'gate.could-not-run-it' =>
        'could not run: ',

    'gate.failed-beside-the-others' =>
        'failed beside the other tests, passed alone: the tests collide when run together; \'git config iz4.jobs 1\' runs them one at a time',

    'gate.is-for-what-changes' =>
        'IS FOR WHAT changes',

    'gate.is-for-who-changes' =>
        'IS FOR WHO changes',

    'gate.the-iz4-is-removed' =>
        'The IZ4 is removed: every commitment with it',

    'gate.nothing-before' =>
        '(none)',

    'gate.no-project-can-change-it' =>
        '  The foundation is the same in every IZ4; no project approval can change it (binding.iz4.you)',

    'gate.before-line' =>
        '  before: {was}',

    'gate.after-line' =>
        '  after:  {now}',

    'gate.what-it-requires-changes' =>
        '{promise}: what a change to it requires changes',

    'gate.removed-line' =>
        '{promise} removed: {was}',

    'gate.added-line' =>
        '{promise} added: {now}',

    'gate.revised-line' =>
        '{promise} revised',

    'gate.to-put-right' =>
        'To put right: {what}',

    'gate.does-not-parse' =>
        'To put right: the candidate IZ4 does not parse: {why}',

    'gate.protection-line' =>
        'Protection of {id}: {kind} - {detail}',

    'gate.ssh-keygen-to-sign' =>
        'ssh-keygen is needed to sign an approval and was not found',

    'gate.ssh-keygen-to-verify' =>
        'ssh-keygen is needed to verify a signature and was not found',

    'gate.no-signature' =>
        'the approval carries no signature',

    'gate.git-could-not-store' =>
        'git could not store the approval',

    'gate.not-an-approval' =>
        'approval is not an iz4-approval/1 document',

    'gate.a-different-proposal' =>
        'approval was for a different proposal: the commitment or protection changes differ',

    'gate.no-approval-for-this' =>
        'no approval for this candidate tree',

    'gate.signed-but-not-checked' =>
        'signed, but no allowed-signers file was given (--approvers or IZ4_APPROVERS), so the signature was not checked',

    'gate.could-not-sign' =>
        'ssh-keygen could not sign: {why}',

    'gate.does-not-verify' =>
        'signature does not verify for {who}: {why}',

    'gate.git-could-not-write' =>
        'git could not write {ref}: {why}',

    'gate.approval-not-found' =>
        'approval file {file} not found',

    'gate.approval-not-text' =>
        'approval file {file} is not readable text',

    'gate.approval-lacks' =>
        'approval lacks {key}',

    'gate.for-another-repository' =>
        'approval is for another repository ({repo})',

    'gate.for-another-base' =>
        'approval was for base {was}, this base is {now}: rebased or merged, so agree again',

    'gate.for-another-tree' =>
        'approval was for tree {was}, the candidate is {now}: the tree changed after approval',

    'gate.a-terminal-approval-under-enforce' =>
        'a terminal approval by {who} is not accepted under --enforce: an acceptance boundary needs an approval signed by an allowed signer',

    'gate.a-name-never-used' =>
        'give the invariant a name the file has never used',

    'gate.keep-the-card-form' =>
        'keep the IZ4 in the card form',

    'gate.run-with-checks' =>
        'run iz4 gate without --no-checks',

    'gate.run-it-yourself' =>
        'run {file} yourself, or raise --timeout',

    'gate.install-its-dependencies' =>
        'install the project\'s dependencies so {file} can run',

    'gate.set-the-check-command' =>
        'set IZ4_CHECK_CMD or --check-cmd so {file} can run',

    'gate.could-not-opt-in' =>
        'could not opt this repository in to the shared hook at {shared}: {why}',

    'gate.on-through-the-shared-hook' =>
        'on, through the shared hook at {shared} (git config iz4.gate enforce)',

    'gate.nothing-to-review' =>
        'Nothing to review: no change in {what}.',

    'gate.no-promise-words-appear' =>
        'No promise\'s own words appear in the change. That means little: read the change against \'iz4 invariants\' if it is consequential.',

    'gate.offline-says-nothing' =>
        'Offline: nothing here says the change keeps or breaks an invariant; only a person or a review can.',

    'gate.the-agent-named-none' =>
        'The agent named no invariant the change could affect.',

    'gate.hook-needs-a-repository' =>
        'not in a Git repository; a hook needs one',

    'gate.not-the-iz4-hook' =>
        '{file} exists and is not the iz4 hook; pass --force to replace it, or call {manual} from it',

    'gate.not-said-what-it-protects' =>
        '(the owner has not said what it protects yet)',

    'gate.the-language-and-file' =>
        'Language and framework: {lang}' ~ "\n" ~ 'File to write: {path}' ~ "\n" ~ '' ~ "\n" ~ '',

    'gate.what-it-is-for' =>
        'IS FOR WHAT? {for-what}' ~ "\n" ~ 'IS FOR WHO? {for-who}' ~ "\n" ~ '' ~ "\n" ~ '',

    'gate.an-example-test' =>
        'An existing test in this repository, to match in style:' ~ "\n" ~ '=== example begin ===' ~ "\n" ~ '{example}' ~ "\n" ~ '=== example end ===' ~ "\n" ~ '' ~ "\n" ~ '',

    'gate.the-file-layout' =>
        'File layout:' ~ "\n" ~ '{layout}' ~ "\n" ~ '',

    'gate.nothing-usable' =>
        'the agent returned nothing usable',

    'gate.the-placeholder-is-in' =>
        'the agent left the placeholder in; nothing was asserted',

    # The unstaged paths, as a person reads them: some named, the rest counted.
    'gate.not-staged.and-more' =>
        ' and {more} more',

    # Within not-staged.
    'gate.not-staged.changes-that-are-not' =>
        ' changes that are not staged',

    'gate.as-foundation-cards' =>
        '{ids} as FOUNDATION cards (sha256 {digest})',

    'gate.a-dependency-is-missing' =>
        '{missing} - install the project\'s dependencies where the gate runs',

    'gate.failing-while-exploring' =>
        '{n} protecting test{ending} failing ({files}): reported, not held, while {the-promise-or-the-promises} still exploring',

    'gate.checks-not-run' =>
        'checks were not run (--no-checks): {skipped} invariant{has-or-s-have} a test naming {it-or-them}, unassessed here',

    'gate.promise-shown' =>
        'PROMISE (unnamed)',

    'gate.make-the-test-pass' =>
        'make {file} pass   ({invariants} is broken; the promise stands as written)',

    'gate.the-shared-hook-only-holds' =>
        'the shared hook at {shared} holds a commit wherever a repository has opted in; it has no advisory form.' ~ "\n" ~ 'next: iz4 gate install --enforce',

    'gate.the-projects-promises.the-project-s-one' =>
        'the project\'s one promise',

    # Within the-projects-promises.
    'gate.the-projects-promises.the-project-s-promises' =>
        'the project\'s {own} promises',

    'gate.reviewed.reviewed-file' =>
        'Reviewed {what}: {files} file',

    # Within reviewed.
    'gate.reviewed.changed-against-the-foundation' =>
        ' changed, against the foundation and {against}.',

    'gate.this-change-touches' =>
        'This change touches, by its own words, {labels}. Look at each before you push:',

    'gate.hooks-run-from-elsewhere' =>
        'core.hooksPath is set to {path}, so Git runs hooks from there, not from .git/hooks; iz4 does not write into a shared hooks directory.' ~ "\n" ~ 'next: add this line to {path}/{hook} yourself: {manual}',

    'gate.there-is-no-scaffold-for' =>
        'no scaffold for language \'{lang}\'; one of {languages}',

    # The opening of what an agent is asked when it drafts a test: what a
    # promise is, and the rules a test must keep.
    'gate.ask-for-a-test' =>
        'Write one test file for the software in this repository, pinning the' ~ "\n" ~ 'promise below.  A promise is enduring intent from the project\'s IZ4' ~ "\n" ~ 'file: WHEN it applies, what must ALWAYS remain true there, and whose' ~ "\n" ~ 'what it PROTECTS; the test is evidence that the software keeps it.' ~ "\n" ~ "\n" ~ 'Rules:' ~ "\n" ~ '- The test must contain an assertion that would FAIL if ALWAYS' ~ "\n" ~ '  stopped being true within WHEN.  A test that passes whatever the' ~ "\n" ~ '  code does is worse than no test: never write one.  Prefer the' ~ "\n" ~ '  smallest real check over a broad fake one.  PROTECTS says what' ~ "\n" ~ '  counts as keeping ALWAYS; it adds no duty of its own to test.' ~ "\n" ~ '- It must exercise this repository\'s actual code, in the style of the' ~ "\n" ~ '  example test given, using the same framework and helpers.  Do not' ~ "\n" ~ '  invent modules, functions, routes or fixtures that the layout does not' ~ "\n" ~ '  show; if you must assume one, name the assumption in a comment.' ~ "\n" ~ '- Do not create, modify or delete any file: a person decides whether' ~ "\n" ~ '  this test is written, after reading it.' ~ "\n",

    # No test runner is known for the language; the example's {file} is shown as it is.
    'gate.no-runner-for' =>
        'no runner known for {language} tests; set IZ4_CHECK_CMD, e.g. \'npm test -- {file}\'',

;

sub gate-in-english(--> Hash) is export { %in-english }
