# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 approve` says and asks: which sentence is said, and
# what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Approve.rakumod, each under a key that begins
# 'approve.', so they can be read, rewritten and translated as writing.
unit module IZ4::Command::Approve::Words;

use IZ4::Settings;
use IZ4::CLI::Talk;
use IZ4::Words;

# ------------------------------------------------------------ before anything is asked

sub what-is-approved($candidate --> Str) is export { $candidate.defined ?? "candidate $candidate" !! phrase('approve.what-is-approved') }

sub behind($behind, $ref --> Str) is export {
    phrase('approve.behind', behind => counted($behind, 'commit'), ref => $ref);
}

# ------------------------------------------------------------ nothing to ask

sub it-failed(%check --> Str) is export {
    phrase('approve.it-failed', check => %check<file>, check-b => %check<invariants>.join(', ')) ~ (%check<detail> ?? ": {%check<detail>}" !! '');
}

sub nothing-needs-agreement($tree --> Str) is export {
    phrase('approve.nothing-needs-agreement', tree => $tree.substr(0, SHORT-ID));
}

sub add-them-and-approve(@unstaged --> Str) is export { phrase('approve.add-them-and-approve', unstaged => @unstaged.join(' ')) }

# ------------------------------------------------------------ what is asked

sub does-it-still-protect($promises --> Str) is export { phrase('approve.does-it-still-protect', it-or-them => $promises == 1 ?? 'it' !! 'them') }

sub and-more-lines($more --> Str)       is export { phrase('approve.and-more-lines', more => counted($more, 'more changed line')) }

sub the-change-in-ways($items --> Str) is export {
    $items == 1
        ?? phrase('approve.the-change-in-ways.this-change-alters-what')
        !! phrase('approve.the-change-in-ways.this-change-alters-what-2', items => $items);
}

sub with-the-answers($question --> Str) is export { $question ~ phrase('approve.with-the-answers') }

sub nothing-agreed($said-no --> Str) is export {
    $said-no
        ?? phrase('approve.nothing-agreed.then-nothing-is-agreed')
        !! phrase('approve.nothing-agreed.no-answer-so-nothing');
}

sub no-difference-in(@files --> Str) is export { phrase('approve.no-difference-in', files => @files.join(', ')) }

# ------------------------------------------------------------ the yes

sub how-the-key-was-found($found --> Str) is export {
    given $found {
        when phrase('approve.how-the-key-was-found.as-last-time') { phrase('approve.how-the-key-was-found.the-key-you-used') }
        when phrase('approve.how-the-key-was-found.as-you-said')  { phrase('approve.how-the-key-was-found.the-key-you-named') }
        default             { phrase('approve.how-the-key-was-found.the-key', key => $_) }
    }
}

sub how-to-sign() is export { (
    phrase('approve.how-to-sign.an-unsigned-yes-counts'),
    phrase('approve.how-to-sign.iz-approve-sign-key'),
) }
