# Copyright Nige Ltd. Author: Nigel Hamilton.
# What iz4's core says, in its own words: finding the IZ4, writing to it,
# naming and withdrawing promises, upgrading iz4, and what it asks an
# agent when it drafts.  The sentences live here, apart from the logic
# that chooses them: lib/IZ4.rakumod.  Beside the settings module, which
# holds the numbers, this one holds the words.
#
# The comments iz4 writes into an IZ4 are not here: they are part of the
# file, and the format keeps them.  Anything the core knows (a limit, the
# foundation's names, an address) comes in as an argument, so this module
# uses nothing of iz4's own.
unit module IZ4::Words;

# ------------------------------------------------------------ finding the file

constant NO-IZ4-IN-OR-ABOVE is export = "No IZ4 found in this directory or its parents.\nRun 'iz4 init' to create one.";
constant NO-SHA256-TOOL     is export = 'no sha256 tool found (need sha256sum, shasum or openssl)';

sub no-such-file($file --> Str)                is export { "$file: no such file" }
sub what-the-parser-said($file, $said --> Str) is export { "$file: $said" }
sub no-git-history($file --> Str)              is export { "No Git history available for $file\n" }

# ------------------------------------------------------------ starting an IZ4

constant FOR-WHAT-IS-EMPTY   is export = 'what is this for? the answer cannot be empty';
constant FOR-WHO-IS-EMPTY    is export = 'who is this for? the answer cannot be empty';
constant THE-ANSWER-IS-EMPTY is export = 'nothing to set: the answer is empty';

sub already-exists-here($name --> Str)              is export { "$name already exists here; not overwriting" }
sub not-this-projects-domain($domain, $why --> Str) is export { "'$domain' cannot be this project's domain: $why" }
sub already-set($which --> Str)                     is export { "$which is already set; use --replace to replace it" }

# ------------------------------------------------------------ reading it

constant NO-PROMISES-YET     is export = "(no promises of its own yet: 'iz4 add' helps you find one)\n";
constant HAS-NONE-OF-ITS-OWN is export = 'it has none of its own yet';

sub no-for-what-in($file --> Str) is export { "no IS FOR WHAT in $file" }
sub no-for-who-in($file --> Str)  is export { "no IS FOR WHO in $file" }
sub unknown-part($part --> Str)   is export { "unknown part '$part'; use for-what, for-who or invariants" }
sub its-own-are(@ids --> Str)     is export { "its own are {@ids.join(', ')}" }

sub named-not-numbered($ref --> Str) is export {
    "'$ref' is a number, and invariants are named, not numbered; 'iz4 show invariants' lists the names";
}

sub no-invariant-by-that-name($ref, $file, $own, @foundation --> Str) is export {
    "no invariant '$ref' in $file; $own, and the foundation is {@foundation.join(', ')}";
}

sub no-invariant-of-its-own($ref, $file, $own --> Str) is export { "no invariant '$ref' in $file; $own" }

sub withdrawn-in-commit($id, $when --> Str) is export {
    my $commit = $when.words[0];
    "PROMISE $id was withdrawn in commit $when; its name is retired and never reused. 'iz4 diff {$commit}~1 $commit' shows what it said.\n";
}

sub withdrawn-some-time($id --> Str) is export {
    "PROMISE $id was withdrawn; its name is retired and never reused. 'iz4 log' shows when, where there is Git history.\n";
}

# ------------------------------------------------------------ withdrawing

sub the-foundation-cannot-be-withdrawn($id --> Str) is export {
    "$id is part of the foundation: it binds every project and cannot be withdrawn by one (binding.iz4.you)";
}

sub already-withdrawn-in($id, $when --> Str) is export { "PROMISE $id was already withdrawn in commit $when" }
sub already-withdrawn($id --> Str)           is export { "PROMISE $id was already withdrawn" }

sub nothing-of-its-own-named($ref, $file --> Str) is export {
    "no invariant '$ref' in $file; 'iz4 show invariants' lists its own";
}

# ------------------------------------------------------------ adding and changing a promise

#| Why a kind the old format accepted no longer has a place in IZ4.
constant %KEPT-ELSEWHERE is export =
    behaviour   => "IZ4 does not record behaviours: describe them in the README or pin them with tests. If one must survive any rewrite, add it as an invariant.",
    constraint  => "IZ4 does not record constraints: implementation limits belong in the README or an ADR. If one protects something that must remain true, add that as an invariant.",
    decision    => "IZ4 does not record decisions: they belong in ADRs and commit messages.",
    direction   => "IZ4 does not record plans: they belong in your issues or roadmap.",
    reference   => "IZ4 does not record references: link standards from the README.",
    requirement => "IZ4 does not record requirements: they belong in issues, a spec tool or tests. If one must survive any rewrite, add it as an invariant.",
    task        => "IZ4 does not record tasks: track them in your issues.";

constant NOTHING-TO-ADD           is export = 'nothing to add: the invariant is empty';
constant THE-REASON-IS-EMPTY      is export = 'nothing to set: the reason is empty';
constant THE-WHEN-IS-EMPTY        is export = 'nothing to set: the WHEN is empty';
constant AN-INVARIANT-NEEDS-WORDS is export = 'an invariant needs words';

constant A-PROMISE-NEEDS-A-WHEN is export =
    'a promise needs a WHEN: the situation it applies in (--when="a private profile can be seen by anyone but its owner")';

constant A-PROMISE-NEEDS-A-PROTECTS is export =
    q{a promise needs a PROTECTS: whose what would be lost if it stopped holding (--protects="a job seeker's current job"). }
    ~ 'If nothing a person would lose comes to mind, this is probably a constraint for the README, not a promise';

sub not-a-name-an-invariant-can-have($id, $why --> Str) is export { "'$id' is not a name an invariant can have: $why" }

sub the-foundation-cannot-be-redefined($id --> Str) is export {
    "$id is part of the foundation: every IZ4 carries it word for word, and it cannot be redefined";
}

sub a-name-only-the-foundation-uses($id, $namespace --> Str) is export {
    "'$id': names directly under $namespace are the foundation's, which is the same in every IZ4; name yours under your project's own domain";
}

sub already-in-the-file($id, $file --> Str) is export { "PROMISE $id is already in $file; a name belongs to one promise" }

sub used-before-in($id, $file --> Str) is export {
    "PROMISE $id was used before in $file (see 'iz4 log'); a name is never reused for a different invariant, so choose a new one";
}

sub the-foundation-is-not-yours-to-change($id --> Str) is export {
    "$id is part of the foundation; its words are the same in every IZ4 and not yours to change";
}

sub already-protects($id --> Str)           is export { "PROMISE $id already has a PROTECTS; use --replace to replace it" }
sub no-promise-named-in($id, $file --> Str) is export { "no promise named $id in $file" }
sub no-line-to-rewrite($id, $label --> Str) is export { "$id has no $label line to rewrite" }

sub would-not-read-back($id --> Str) is export {
    "$id would not read back word for word, so nothing was written; this is a bug in iz4, please report the words";
}

sub governance-would-not-read-back($id --> Str) is export {
    "$id would not read back with its governance as meant, so nothing was written; this is a bug in iz4, please report it";
}

# ------------------------------------------------------------ upgrading iz4

sub no-published-iz4-for($system, $hardware --> Str) is export {
    "no published iz4 for $system on $hardware; install from source with the install script";
}

sub no-latest-release-at($where --> Str)            is export { "could not find the latest release at $where" }
sub could-not-download($asset, $tag, $from --> Str) is export { "could not download $asset $tag from $from" }
sub checksum-mismatch($asset, $tag --> Str)         is export { "checksum mismatch for $asset $tag; nothing was replaced" }
sub could-not-replace($self --> Str)                is export { "could not replace $self; is it writable?" }
sub does-not-run-here($asset --> Str)               is export { "the downloaded $asset does not run here; nothing was replaced" }

sub says-it-is-another($asset, $said, $want --> Str) is export {
    "the downloaded $asset says it is '$said', not $want; nothing was replaced";
}

sub installed-as-a-distribution($command --> Str) is export {
    "this iz4 was installed as a Raku distribution; upgrade it with: $command";
}

sub a-developer-checkout($root --> Str) is export {
    "$root has local changes; this looks like a developer checkout, so upgrade it yourself";
}

constant NO-UPSTREAM is export = 'this checkout tracks no upstream branch; re-run the installer';

sub could-not-reach-the-source($why --> Str) is export { "could not reach the update source: $why" }
sub the-update-failed($why --> Str)          is export { "update failed: $why; re-run the installer" }
sub no-longer-runs($to --> Str)              is export { "updated to $to but iz4 no longer runs; re-run the installer" }

# ------------------------------------------------------------ what an agent is asked

#| What every drafting prompt says about length.
sub the-brevity-rule($words, $because-words --> Str) is export {
    qq:to/END/;
    Be brief.  An IZ4 is not a specification: it is read before every
    change, and a long line is skimmed.  Each invariant is one plain
    sentence of at most $words words, and each reason at most $because-words.  State the
    one promise and stop: no lists, exceptions, examples or mechanisms.
    If it needs an 'and', it is probably two invariants; give the stronger.
    Too long: 'Customer payment details, including card numbers, expiry
    dates and billing addresses, are never written to logs, caches,
    analytics events or error reports in any environment.'
    Right: 'Payment details never leave the payment system.'
    END
}

#| The start of the prompt that asks for drafts to be said again, shorter.
constant ASK-TO-SHORTEN is export = q:to/END/;
    These lines were drafted for a system's IZ4 file, which holds the few
    things that must stay true of it.  They are too long.  An IZ4 is not
    a specification: a long line is skimmed, and a skimmed invariant is
    a lost one.

    Say each again in one plain sentence within its limit.  Keep the one
    promise that matters most and drop lists, exceptions, examples and
    mechanisms.  Where a line holds two promises, keep the stronger.
    Never add anything that was not there.

    Reply with one line for each and nothing else, in exactly this form:
    1: <the shorter words>

    The lines:
    END

sub a-line-to-shorten($n, $limit, $words --> Str) is export { "$n (at most $limit words): $words" }

#| The start of the prompt for a first draft of what a system is for and
#| who it is for, read off the repository.
constant ASK-FOR-THE-PURPOSE is export = q:to/END/;
    You are helping a developer write the first two lines of the IZ4 file
    for the system in this repository.  IZ4 means Is For.

    Read the evidence below and answer two questions in plain words, one
    sentence each, as the people who own this would say it.  Say what it
    is for, not how it is built: no frameworks, languages or file names.
    If you cannot tell, say what you can and keep it short.  Each answer
    is at most 20 words: a person reads these two lines before every
    change, so they must take a breath to read, not a minute.

    Reply with exactly two lines and nothing else:
    FOR WHAT: <what this system is for>
    FOR WHO: <who it is for>

    Evidence from the codebase:
    END

#| The prompt for new words for an invariant the software no longer keeps.
sub ask-to-reword($id, $text, $because, $failure, $words --> Str) is export {
    qq:to/END/;
    A system's IZ4 file holds the few things that must stay true of it.
    One of them no longer matches the software, and its owner has decided
    the software is right and the words are out of date.

    PROMISE $id
      ALWAYS    $text
      PROTECTS  {$because || '(nothing said)'}

    What its test reported:
    {$failure || '(nothing)'}

    Write the promise again so that it says what is true of the software
    now, keeping as much of the original as still holds.  One
    plain sentence of at most $words words, and no longer than the original
    unless it must be.  No implementation detail, lists or exceptions: an
    IZ4 is not a specification.  If you cannot tell what is true now, say
    so instead.

    Reply with exactly one line and nothing else:
    INVARIANT: <the new words>
    or
    CANNOT: <why not>

    Evidence from the codebase:
    END
}

#| The prompt for repository analysis.  Its job is to keep IZ4 small.
#| BREVITY-RULE is where the brevity rule goes.
constant ASK-FOR-SUGGESTIONS is export = q:to/END/;
    You are helping a developer find the few enduring invariants of the
    system in this repository, for its IZ4 file.

    IZ4 means Is For.  An IZ4 answers three questions: what is this system
    for, who is it for, and what must remain true for it to keep serving
    them.  It is deliberately incomplete.

    Do not try to make IZ4 complete.  Try to make it small.

    Every IZ4 carries the foundation word for word: Invariant Zero, humans
    first, then do no harm, human agency, honesty and the binding.
    Do not restate it; propose only this project's own invariants.

    The golden test: if the whole system were rewritten tomorrow,
    would we regret not telling the people and agents rebuilding it this?
    If yes: does it describe enduring intent rather than today's
    implementation?  If yes: how does it matter to what the system is
    for, who it is for, or the inherited foundation?  Only a meaningful
    answer to all three makes a strong candidate.

    - An observed behaviour is not automatically an invariant.
    - Tests passing today do not prove something belongs in IZ4.
    - Repeated implementation patterns do not prove something belongs in IZ4.
    - Framework, language, database and library choices do not normally
      belong in IZ4.
    - Requirements, settings, plans, tasks and acceptance criteria do not
      belong in IZ4.
    - When the distinction depends on product intent the repository cannot
      show, classify it POSSIBLE and write the question to ask the owner.
      Never invent intent.
    - Propose at most 3 STRONG and at most 4 POSSIBLE.  Fewer, stronger
      invariants are better than apparent completeness.  None is an
      acceptable answer.
    - For IMPLEMENTATION and NOT IZ4 give at most 3 of the most tempting
      examples, so the developer sees why they were left out.

    BREVITY-RULE
    Reply with one item per line and nothing else, in exactly this form:
    STRONG | what must remain true, in one short sentence | BECAUSE: why it must survive, shorter still | evidence
    POSSIBLE | the candidate | the question only the owner can answer
    IMPLEMENTATION | what you observed | where it belongs instead
    NOT IZ4 | what you observed | where it belongs instead

    The current IZ4:
    END

constant NONE-YET                   is export = '(none yet)';
constant EVIDENCE-FROM-THE-CODEBASE is export = "\n\nEvidence from the codebase:\n";

# ------------------------------------------------------------ the agent packet

sub no-packet-from-an-invalid-iz4(@problems --> Str) is export {
    "cannot build an agent packet from an invalid IZ4:\n" ~ @problems.join("\n") ~ "\nfix it first (iz4 check)";
}

constant THE-PACKET-PROVES-NOTHING is export = 'this packet proves neither that an agent read it nor that the software conforms to anything in it';

# ------------------------------------------------------------ the register

constant NOT-CONNECTED is export = "not connected to a register; run 'iz4 register' for the steps";

sub no-address-from-the-reports-url($what, $url --> Str) is export {
    "cannot derive the $what address from the stored reports URL ($url); reconnect with 'iz4 register --url=...'";
}

constant NO-REPOSITORY-FOR-GITHUB  is export = 'not in a Git repository; --github sets up the repository the IZ4 lives in';
constant THE-WORKFLOW-DIFFERS      is export = '.github/workflows/iz4.yml already exists and differs; remove it, or pass --force to replace it';
constant EVIDENCE-NEEDS-A-REVISION is export = 'not in a Git repository; evidence must bind to an exact revision';
constant CURL-IS-NEEDED            is export = 'curl is required to talk to the register and was not found';

# ------------------------------------------------------------ Git

constant GIT-CANNOT-RUN is export = 'git is not installed or cannot be run';
sub no-history-for($name --> Str) is export { "No Git history available for $name" }
