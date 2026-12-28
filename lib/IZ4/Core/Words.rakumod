# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what the core says: finding the IZ4, writing to it, naming and
# withdrawing promises, upgrading iz4, and the prompts an agent is given
# when it drafts: which sentence is said, and what goes in it.  The
# sentences themselves are in lib/IZ4/Words/EN/Core.rakumod, each under a
# key that begins 'core.', so they can be read, rewritten and translated
# as writing.
#
# The comments iz4 writes into an IZ4 are not here: they are part of the
# file, and the format keeps them.  Anything the core knows (a limit, the
# foundation's names, an address) comes in as an argument, so this module
# uses nothing of iz4's own but the dictionary.
unit module IZ4::Core::Words;

use IZ4::Words;

# ------------------------------------------------------------ reading it

sub its-own-are(@ids --> Str)     is export { phrase('core.its-own-are', ids => @ids.join(', ')) }

sub no-invariant-by-that-name($ref, $file, $own, @foundation --> Str) is export {
    phrase('core.no-invariant-by-that-name', ref => $ref, file => $file, own => $own, foundation => @foundation.join(', '));
}

sub withdrawn-in-commit($id, $when --> Str) is export {
    my $commit = $when.words[0];
    phrase('core.withdrawn-in-commit', id => $id, when => $when, commit => $commit);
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

sub a-promise-needs-a-protects() is export { phrase('core.a-promise-needs-a-protects') }

# ------------------------------------------------------------ what an agent is asked

#| What every drafting prompt says about length.
sub the-brevity-rule($words, $protects-words --> Str) is export {
    qq:to/END/;
    Be brief.  An IZ4 is not a specification: it is read before every
    change, and a long line is skimmed.  Each invariant is one plain
    sentence of at most $words words, and each reason at most $protects-words.  State the
    one promise and stop: no lists, exceptions, examples or mechanisms.
    If it needs an 'and', it is probably two invariants; give the stronger.
    Too long: phrase('core.the-brevity-rule.customer-payment-details-including')
    Right: phrase('core.the-brevity-rule.payment-details-never-leave')
    END
}

#| The start of the prompt that asks for drafts to be said again, shorter.
sub ask-to-shorten() is export { phrase('core.ask-to-shorten') }

sub a-line-to-shorten($n, $limit, $words --> Str) is export { "$n (at most $limit words): $words" }

#| The start of the prompt for a first draft of what a system is for and
#| who it is for, read off the repository.
sub ask-for-the-purpose() is export { phrase('core.ask-for-the-purpose') }

#| The prompt for new words for an invariant the software no longer keeps.
sub ask-to-reword($id, $text, $protects, $failure, $words --> Str) is export {
    qq:to/END/;
    A system's IZ4 file holds the few things that must stay true of it.
    One of them no longer matches the software, and its owner has decided
    the software is right and the words are out of date.

    PROMISE $id
      ALWAYS    $text
      PROTECTS  {$protects || '(nothing said)'}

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
sub ask-for-suggestions() is export { phrase('core.ask-for-suggestions') }

constant NONE-YET                   is export = '(none yet)';

# ------------------------------------------------------------ the agent packet

sub no-packet-from-an-invalid-iz4(@problems --> Str) is export {
    phrase('core.no-packet-from-an-invalid-iz4.cannot-build-an-agent') ~ @problems.join("\n") ~ phrase('core.no-packet-from-an-invalid-iz4.fix-it-first-iz');
}
