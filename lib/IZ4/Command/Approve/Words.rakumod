# What 'iz4 approve' says, in its own words.  The sentences live here, apart
# from the logic that chooses them: lib/IZ4/Command/Approve.rakumod asks
# for a person's yes and records it, and decides which one is said.  A
# sentence with something in it is a sub named for the moment it is said;
# a sentence that never changes is a constant.
unit module IZ4::Command::Approve::Words;

use IZ4::Settings;
use IZ4::CLI::Talk;

# ------------------------------------------------------------ before anything is asked

constant SIGN-NEEDS-BY is export = '--sign needs --by=YOU, the name the gate knows your key by. Once is enough: it is remembered.';

sub what-is-approved($candidate --> Str) is export { $candidate.defined ?? "candidate $candidate" !! 'the staged change' }
sub no-key-at($key --> Str)               is export { "there is no key at $key" }

sub behind(Int $behind, Str $ref --> Str) is export {
    "This change is {counted($behind, 'commit')} behind $ref, and an approval covers this exact tree. Rebase first, or you will be asked again.";
}

# ------------------------------------------------------------ nothing to ask

constant AN-INVARIANT-NO-LONGER-HOLDS is export
    = "Nothing to agree to yet: an invariant no longer holds. At a terminal, 'iz4 approve' asks which is right, the software or the invariant.";
constant A-FINDING-IS-NOT-A-PROPOSAL is export = 'Nothing to approve: a blocked finding is not a proposal. Fix it first.';

sub it-failed(%check --> Str) is export {
    "  ✗ {%check<file>} ({%check<invariants>.join(', ')}) failed" ~ (%check<detail> ?? ": {%check<detail>}" !! '');
}

sub nothing-needs-agreement(Str $tree --> Str) is export {
    "Nothing needs agreement for candidate tree {$tree.substr(0, SHORT-ID)}: no commitment or protection changed.";
}

sub not-judged-yet(Str $unstaged --> Str) is export { "? Not judged: $unstaged." }
sub add-them-and-approve(@unstaged --> Str) is export { "next:  git add {@unstaged.join(' ')}   then iz4 approve again" }

constant THIS-CHANGE-ALTERS   is export = 'This change alters what the software promises:';
constant IT-NEEDS-A-PERSON    is export = 'pending: agreement needs a person. At a terminal, they run:   iz4 approve';
constant NOTHING-WAS-RECORDED is export = 'Nothing was recorded.';

# ------------------------------------------------------------ what is asked

constant IS-THAT-RIGHT is export = 'Is that right?';

sub does-it-still-protect(Int $promises --> Str) is export { "Does it still protect {$promises == 1 ?? 'it' !! 'them'}?" }

sub several-promises(Int $promises, Str $kind, Str $detail --> Str) is export {
    "Protection of $promises promises: $kind - $detail";
}

sub what-changed-heading(Str $file --> Str) is export { "What changed in $file:" }
sub and-more-lines(Int $more --> Str)       is export { "  ... and {counted($more, 'more changed line')}; s shows them all" }

sub the-change-in-ways(Int $items --> Str) is export {
    $items == 1
        ?? 'This change alters what the software promises. Is it what you mean?'
        !! "This change alters what the software promises in $items ways. One at a time:";
}

sub one-of(Int $i, Int $items --> Str) is export { "$i of $items" }

sub with-the-answers(Str $question --> Str) is export { $question ~ ' [y yes / n no / s show the change] ' }

constant SAY-Y-N-OR-S is export = 'Type y if that is what you mean, n if it is not, s to see the whole change.';

sub nothing-agreed(Bool $said-no --> Str) is export {
    $said-no
        ?? 'Then nothing is agreed and nothing was recorded. Put the IZ4 or its tests the way you mean them, and commit again.'
        !! 'No answer, so nothing was recorded.';
}

sub no-difference-in(@files --> Str) is export { "  (Git shows no difference in {@files.join(', ')})\n" }

# ------------------------------------------------------------ the yes

sub written-to(Str $out --> Str) is export { "approval written to $out" }

sub the-yes-is-recorded(Str $who, Str $key, Str $how-found --> Str) is export {
    "✓ Your yes is recorded, signed by $who with $key, $how-found.";
}

sub recorded-unsigned(Str $who --> Str) is export { "✓ Your yes is recorded by $who, unsigned." }

constant IT-COVERS-THIS-CHANGE is export = '  It covers this exact change. If the change is edited, you will be asked again.';

sub kept-in-git(Str $ref --> Str) is export { "  Kept in Git as $ref." }

constant SOMEONE-AT-THIS-TERMINAL is export = 'someone at this terminal';

sub how-the-key-was-found(Str $found --> Str) is export {
    given $found {
        when 'as last time' { 'the key you used last time' }
        when 'as you said'  { 'the key you named' }
        default             { "the key $_" }
    }
}

constant HOW-TO-SIGN is export = (
    'An unsigned yes counts on this machine only. To sign it, say once which key is yours:',
    '  iz4 approve --sign=KEY --by=YOU      (remembered after that)',
);

# ------------------------------------------------------------ sending it

sub send-it-to(Str $remote --> Str)         is export { "Send your yes to $remote too, so the check there accepts it? [Y/n] " }
sub not-sent(Str $remote, Str $ref --> Str) is export { "Not sent. When you want it there: git push $remote $ref" }
sub sent-to(Str $remote --> Str)            is export { "✓ Sent to $remote. Nothing more to do: the commit can go ahead." }

sub could-not-send(Str $why, Str $remote, Str $ref --> Str) is export {
    "Could not send it ($why). When you can: git push $remote $ref";
}
