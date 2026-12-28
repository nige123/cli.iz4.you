# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Core;

# What iz4 says under the key 'core.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'core.no-iz4-in-or-above' =>
        'No IZ4 found in this directory or its parents.' ~ "\n" ~ 'Run \'iz4 init\' to create one.',

    'core.no-sha256-tool' =>
        'no sha256 tool found (need sha256sum, shasum or openssl)',

    'core.no-such-file' =>
        '{file}: no such file',

    'core.cannot-read-every-line' =>
        '{file} has a line iz4 cannot read as cards, so it changes nothing. Line {line}: {said}. To fix: {fix}',

    'core.no-git-history' =>
        'No Git history available for {file}' ~ "\n" ~ '',

    'core.for-what-is-empty' =>
        'what is this for? the answer cannot be empty',

    'core.for-who-is-empty' =>
        'who is this for? the answer cannot be empty',

    'core.the-answer-is-empty' =>
        'nothing to set: the answer is empty',

    'core.already-exists-here' =>
        '{name} already exists here; not overwriting',

    'core.not-this-projects-domain' =>
        '\'{domain}\' cannot be this project\'s domain: {why}',

    'core.already-set' =>
        '{which} is already set; use --replace to replace it',

    'core.no-promises-yet' =>
        '(no promises of its own yet: \'iz4 add\' helps you find one)' ~ "\n" ~ '',

    'core.has-none-of-its-own' =>
        'it has none of its own yet',

    'core.no-for-what-in' =>
        'no IS FOR WHAT in {file}',

    'core.no-for-who-in' =>
        'no IS FOR WHO in {file}',

    'core.unknown-part' =>
        'unknown part \'{part}\'; use for-what, for-who or invariants',

    'core.named-not-numbered' =>
        '\'{ref}\' is a number, and invariants are named, not numbered; \'iz4 show invariants\' lists the names',

    'core.no-invariant-of-its-own' =>
        'no invariant \'{ref}\' in {file}; {own}',

    'core.withdrawn-some-time' =>
        'PROMISE {id} was withdrawn; its name is retired and never reused. \'iz4 log\' shows when, where there is Git history.' ~ "\n" ~ '',

    'core.the-foundation-cannot-be-withdrawn' =>
        '{id} is part of the foundation: it binds every project and cannot be withdrawn by one (binding.iz4.you)',

    'core.already-withdrawn-in' =>
        'PROMISE {id} was already withdrawn in commit {when}',

    'core.already-withdrawn' =>
        'PROMISE {id} was already withdrawn',

    'core.nothing-of-its-own-named' =>
        'no invariant \'{ref}\' in {file}; \'iz4 show invariants\' lists its own',

    'core.nothing-to-add' =>
        'nothing to add: the invariant is empty',

    'core.the-reason-is-empty' =>
        'nothing to set: the reason is empty',

    'core.the-when-is-empty' =>
        'nothing to set: the WHEN is empty',

    'core.an-invariant-needs-words' =>
        'an invariant needs words',

    'core.a-promise-needs-a-when' =>
        'a promise needs a WHEN: the situation it applies in (--when="a private profile can be seen by anyone but its owner")',

    'core.not-a-name-an-invariant-can-have' =>
        '\'{id}\' is not a name an invariant can have: {why}',

    'core.the-foundation-cannot-be-redefined' =>
        '{id} is part of the foundation: every IZ4 carries it word for word, and it cannot be redefined',

    'core.a-name-only-the-foundation-uses' =>
        '\'{id}\': names directly under {namespace} are the foundation\'s, which is the same in every IZ4; name yours under your project\'s own domain',

    'core.already-in-the-file' =>
        'PROMISE {id} is already in {file}; a name belongs to one promise',

    'core.used-before-in' =>
        'PROMISE {id} was used before in {file} (see \'iz4 log\'); a name is never reused for a different invariant, so choose a new one',

    'core.the-foundation-is-not-yours-to-change' =>
        '{id} is part of the foundation; its words are the same in every IZ4 and not yours to change',

    'core.already-protects' =>
        'PROMISE {id} already has a PROTECTS; use --replace to replace it',

    'core.no-promise-named-in' =>
        'no promise named {id} in {file}',

    'core.no-line-to-rewrite' =>
        '{id} has no {label} line to rewrite',

    'core.would-not-read-back' =>
        '{id} would not read back word for word, so nothing was written; this is a bug in iz4, please report the words',

    'core.governance-would-not-read-back' =>
        '{id} would not read back with its governance as meant, so nothing was written; this is a bug in iz4, please report it',

    'core.no-published-iz4-for' =>
        'no published iz4 for {system} on {hardware}; install from source with the install script',

    'core.no-latest-release-at' =>
        'could not find the latest release at {where}',

    'core.could-not-download' =>
        'could not download {asset} {tag} from {from}',

    'core.checksum-mismatch' =>
        'checksum mismatch for {asset} {tag}; nothing was replaced',

    'core.could-not-replace' =>
        'could not replace {self}; is it writable?',

    'core.does-not-run-here' =>
        'the downloaded {asset} does not run here; nothing was replaced',

    'core.says-it-is-another' =>
        'the downloaded {asset} says it is \'{said}\', not {want}; nothing was replaced',

    'core.installed-as-a-distribution' =>
        'this iz4 was installed as a Raku distribution; upgrade it with: {command}',

    'core.a-developer-checkout' =>
        '{root} has local changes; this looks like a developer checkout, so upgrade it yourself',

    'core.no-upstream' =>
        'this checkout tracks no upstream branch; re-run the installer',

    'core.could-not-reach-the-source' =>
        'could not reach the update source: {why}',

    'core.the-update-failed' =>
        'update failed: {why}; re-run the installer',

    'core.no-longer-runs' =>
        'updated to {to} but iz4 no longer runs; re-run the installer',

    'core.evidence-from-the-codebase' =>
        '' ~ "\n" ~ '' ~ "\n" ~ 'Evidence from the codebase:' ~ "\n" ~ '',

    'core.the-packet-proves-nothing' =>
        'this packet proves neither that an agent read it nor that the software conforms to anything in it',

    'core.not-connected' =>
        'not connected to a register; run \'iz4 register\' for the steps',

    'core.no-address-from-the-reports-url' =>
        'cannot derive the {what} address from the stored reports URL ({url}); reconnect with \'iz4 register --url=...\'',

    'core.no-repository-for-github' =>
        'not in a Git repository; --github sets up the repository the IZ4 lives in',

    'core.the-workflow-differs' =>
        '.github/workflows/iz4.yml already exists and differs; remove it, or pass --force to replace it',

    'core.evidence-needs-a-revision' =>
        'not in a Git repository; evidence must bind to an exact revision',

    'core.curl-is-needed' =>
        'curl is required to talk to the register and was not found',

    'core.git-cannot-run' =>
        'git is not installed or cannot be run',

    'core.no-history-for' =>
        'No Git history available for {name}',

    'core.its-own-are' =>
        'its own are {ids}',

    'core.no-invariant-by-that-name' =>
        'no invariant \'{ref}\' in {file}; {own}, and the foundation is {foundation}',

    'core.withdrawn-in-commit' =>
        'PROMISE {id} was withdrawn in commit {when}; its name is retired and never reused. \'iz4 diff {commit}~1 {commit}\' shows what it said.' ~ "\n",

    'core.a-promise-needs-a-protects' =>
        'a promise needs a PROTECTS: whose what would be lost if it stopped holding (--protects="a job seeker\'s current job"). If nothing a person would lose comes to mind, this is probably a constraint for the README, not a promise',

    # What every drafting prompt says about length.
    'core.the-brevity-rule.customer-payment-details-including' =>
        'Customer payment details, including card numbers, expiry' ~ "\n" ~ '    dates and billing addresses, are never written to logs, caches,' ~ "\n" ~ '    analytics events or error reports in any environment.',

    # Within the-brevity-rule.
    'core.the-brevity-rule.payment-details-never-leave' =>
        'Payment details never leave the payment system.',

    # The start of the prompt that asks for drafts to be said again, shorter.
    'core.ask-to-shorten' =>
        'These lines were drafted for a system\'s IZ4 file, which holds the few' ~ "\n" ~ 'things that must stay true of it.  They are too long.  An IZ4 is not' ~ "\n" ~ 'a specification: a long line is skimmed, and a skimmed invariant is' ~ "\n" ~ 'a lost one.' ~ "\n" ~ "\n" ~ 'Say each again in one plain sentence within its limit.  Keep the one' ~ "\n" ~ 'promise that matters most and drop lists, exceptions, examples and' ~ "\n" ~ 'mechanisms.  Where a line holds two promises, keep the stronger.' ~ "\n" ~ 'Never add anything that was not there.' ~ "\n" ~ "\n" ~ 'Reply with one line for each and nothing else, in exactly this form:' ~ "\n" ~ '1: <the shorter words>' ~ "\n" ~ "\n" ~ 'The lines:' ~ "\n",

    # The start of the prompt for a first draft of what a system is for and
    # who it is for, read off the repository.
    'core.ask-for-the-purpose' =>
        'You are helping a developer write the first two lines of the IZ4 file' ~ "\n" ~ 'for the system in this repository.  IZ4 means Is For.' ~ "\n" ~ "\n" ~ 'Read the evidence below and answer two questions in plain words, one' ~ "\n" ~ 'sentence each, as the people who own this would say it.  Say what it' ~ "\n" ~ 'is for, not how it is built: no frameworks, languages or file names.' ~ "\n" ~ 'If you cannot tell, say what you can and keep it short.  Each answer' ~ "\n" ~ 'is at most 20 words: a person reads these two lines before every' ~ "\n" ~ 'change, so they must take a breath to read, not a minute.' ~ "\n" ~ "\n" ~ 'Reply with exactly two lines and nothing else:' ~ "\n" ~ 'FOR WHAT: <what this system is for>' ~ "\n" ~ 'FOR WHO: <who it is for>' ~ "\n" ~ "\n" ~ 'Evidence from the codebase:' ~ "\n",

    # The prompt for repository analysis.  Its job is to keep IZ4 small.
    # BREVITY-RULE is where the brevity rule goes.
    'core.ask-for-suggestions' =>
        'You are helping a developer find the few enduring invariants of the' ~ "\n" ~ 'system in this repository, for its IZ4 file.' ~ "\n" ~ "\n" ~ 'IZ4 means Is For.  An IZ4 answers three questions: what is this system' ~ "\n" ~ 'for, who is it for, and what must remain true for it to keep serving' ~ "\n" ~ 'them.  It is deliberately incomplete.' ~ "\n" ~ "\n" ~ 'Do not try to make IZ4 complete.  Try to make it small.' ~ "\n" ~ "\n" ~ 'Every IZ4 carries the foundation word for word: Invariant Zero, humans' ~ "\n" ~ 'first, then do no harm, human agency, honesty and the binding.' ~ "\n" ~ 'Do not restate it; propose only this project\'s own invariants.' ~ "\n" ~ "\n" ~ 'The golden test: if the whole system were rewritten tomorrow,' ~ "\n" ~ 'would we regret not telling the people and agents rebuilding it this?' ~ "\n" ~ 'If yes: does it describe enduring intent rather than today\'s' ~ "\n" ~ 'implementation?  If yes: how does it matter to what the system is' ~ "\n" ~ 'for, who it is for, or the inherited foundation?  Only a meaningful' ~ "\n" ~ 'answer to all three makes a strong candidate.' ~ "\n" ~ "\n" ~ '- An observed behaviour is not automatically an invariant.' ~ "\n" ~ '- Tests passing today do not prove something belongs in IZ4.' ~ "\n" ~ '- Repeated implementation patterns do not prove something belongs in IZ4.' ~ "\n" ~ '- Framework, language, database and library choices do not normally' ~ "\n" ~ '  belong in IZ4.' ~ "\n" ~ '- Requirements, settings, plans, tasks and acceptance criteria do not' ~ "\n" ~ '  belong in IZ4.' ~ "\n" ~ '- When the distinction depends on product intent the repository cannot' ~ "\n" ~ '  show, classify it POSSIBLE and write the question to ask the owner.' ~ "\n" ~ '  Never invent intent.' ~ "\n" ~ '- Propose at most 3 STRONG and at most 4 POSSIBLE.  Fewer, stronger' ~ "\n" ~ '  invariants are better than apparent completeness.  None is an' ~ "\n" ~ '  acceptable answer.' ~ "\n" ~ '- For IMPLEMENTATION and NOT IZ4 give at most 3 of the most tempting' ~ "\n" ~ '  examples, so the developer sees why they were left out.' ~ "\n" ~ '- Draft each STRONG and POSSIBLE candidate whole, as a card the owner' ~ "\n" ~ '  can take or edit: WHEN says in a few words when it applies, and NAME' ~ "\n" ~ '  is two or three lowercase words joined by hyphens that name the promise' ~ "\n" ~ '  (charged-once, private-profiles).  The project\'s domain is added to it.' ~ "\n" ~ "\n" ~ 'BREVITY-RULE' ~ "\n" ~ 'Reply with one item per line and nothing else, in exactly this form:' ~ "\n" ~ 'STRONG | what must remain true, in one short sentence | PROTECTS: why it must survive, shorter still | evidence | WHEN: when it applies | NAME: its-name' ~ "\n" ~ 'POSSIBLE | the candidate | the question only the owner can answer | WHEN: when it applies | PROTECTS: why it would matter | NAME: its-name' ~ "\n" ~ 'IMPLEMENTATION | what you observed | where it belongs instead' ~ "\n" ~ 'NOT IZ4 | what you observed | where it belongs instead' ~ "\n" ~ "\n" ~ 'The current IZ4:' ~ "\n",

    'core.no-packet-from-an-invalid-iz4.cannot-build-an-agent' =>
        'cannot build an agent packet from an invalid IZ4:' ~ "\n",

    # Within no-packet-from-an-invalid-iz4.
    'core.no-packet-from-an-invalid-iz4.fix-it-first-iz' =>
        "\n" ~ 'fix it first (iz4 check)',

;

sub core-in-english(--> Hash) is export { %in-english }
