# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Approve;

# What iz4 says under the key 'approve.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'approve.sign-needs-by' =>
        '--sign needs --by=YOU, the name the gate knows your key by. Once is enough: it is remembered.',

    'approve.no-key-at' =>
        'there is no key at {key}',

    'approve.an-invariant-no-longer-holds' =>
        'Nothing to agree to yet: an invariant no longer holds. At a terminal, \'iz4 approve\' asks which is right, the software or the invariant.',

    'approve.a-finding-is-not-a-proposal' =>
        'Nothing to approve: a blocked finding is not a proposal. Fix it first.',

    'approve.not-judged-yet' =>
        '? Not judged: {unstaged}.',

    'approve.this-change-alters' =>
        'This change alters what the software promises:',

    'approve.it-needs-a-person' =>
        'pending: agreement needs a person. At a terminal, they run:   iz4 approve',

    'approve.nothing-was-recorded' =>
        'Nothing was recorded.',

    'approve.is-that-right' =>
        'Is that right?',

    'approve.several-promises' =>
        'Protection of {promises} promises: {kind} - {detail}',

    'approve.what-changed-heading' =>
        'What changed in {file}:',

    'approve.one-of' =>
        '{i} of {items}',

    'approve.say-y-n-or-s' =>
        'Type y if that is what you mean, n if it is not, s to see the whole change.',

    'approve.written-to' =>
        'approval written to {out}',

    'approve.the-yes-is-recorded' =>
        '✓ Your yes is recorded, signed by {who} with {key}, {how-found}.',

    'approve.recorded-unsigned' =>
        '✓ Your yes is recorded by {who}, unsigned.',

    'approve.it-covers-this-change' =>
        '  It covers this exact change. If the change is edited, you will be asked again.',

    'approve.kept-in-git' =>
        '  Kept in Git as {ref}.',

    'approve.someone-at-this-terminal' =>
        'someone at this terminal',

    'approve.send-it-to' =>
        'Send your yes to {remote} too, so the check there accepts it? [Y/n] ',

    'approve.not-sent' =>
        'Not sent. When you want it there: git push {remote} {ref}',

    'approve.sent-to' =>
        '✓ Sent to {remote}. Nothing more to do: the commit can go ahead.',

    'approve.could-not-send' =>
        'Could not send it ({why}). When you can: git push {remote} {ref}',

    'approve.what-is-approved' =>
        'the staged change',

    'approve.behind' =>
        'This change is {behind} behind {ref}, and an approval covers this exact tree. Rebase first, or you will be asked again.',

    'approve.it-failed' =>
        '  ✗ {check} ({check-b}) failed',

    'approve.nothing-needs-agreement' =>
        'Nothing needs agreement for candidate tree {tree}: no commitment or protection changed.',

    'approve.add-them-and-approve' =>
        'next:  git add {unstaged}   then iz4 approve again',

    'approve.does-it-still-protect' =>
        'Does it still protect {it-or-them}?',

    'approve.and-more-lines' =>
        '  ... and {more}; s shows them all',

    'approve.the-change-in-ways.this-change-alters-what' =>
        'This change alters what the software promises. Is it what you mean?',

    # Within the-change-in-ways.
    'approve.the-change-in-ways.this-change-alters-what-2' =>
        'This change alters what the software promises in {items} ways. One at a time:',

    'approve.with-the-answers' =>
        ' [y yes / n no / s show the change] ',

    'approve.nothing-agreed.then-nothing-is-agreed' =>
        'Then nothing is agreed and nothing was recorded. Put the IZ4 or its tests the way you mean them, and commit again.',

    # Within nothing-agreed.
    'approve.nothing-agreed.no-answer-so-nothing' =>
        'No answer, so nothing was recorded.',

    'approve.no-difference-in' =>
        '  (Git shows no difference in {files})' ~ "\n",

    'approve.how-the-key-was-found.as-last-time' =>
        'as last time',

    # Within how-the-key-was-found.
    'approve.how-the-key-was-found.the-key-you-used' =>
        'the key you used last time',

    # Within how-the-key-was-found.
    'approve.how-the-key-was-found.as-you-said' =>
        'as you said',

    # Within how-the-key-was-found.
    'approve.how-the-key-was-found.the-key-you-named' =>
        'the key you named',

    # Within how-the-key-was-found.
    'approve.how-the-key-was-found.the-key' =>
        'the key {key}',

    'approve.how-to-sign.an-unsigned-yes-counts' =>
        'An unsigned yes counts on this machine only. To sign it, say once which key is yours:',

    # Within how-to-sign().
    'approve.how-to-sign.iz-approve-sign-key' =>
        '  iz4 approve --sign=KEY --by=YOU      (remembered after that)',

;

sub approve-in-english(--> Hash) is export { %in-english }
