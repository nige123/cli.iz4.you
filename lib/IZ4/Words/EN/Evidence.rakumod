# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Evidence;

# What iz4 says under the key 'evidence.…', in English: naming a promise
# exactly, writing its statement, checking an evidence pack.  A name in
# braces is a slot the code fills.

my %in-english =

    # Under a PromiseRef: the authority is the file's own word for itself.
    'evidence.authority-not-checked' =>
        'authority is what the file says ({authority}); iz4 has not checked who owns it.',

    # A foundation name given to inspect or statement.
    'evidence.foundation-is-not-yours' =>
        '{which} is part of the foundation, the same in every IZ4: it is not a project\'s own promise to declare',

    # iz4 evidence preview: what would leave, before anything does.
    'evidence.preview.nothing-sent' =>
        'Nothing was sent. {destination} would receive these {count} statements, whole, into your workspace:',

    'evidence.preview.none' =>
        '  none: nothing in this pack is a kind the register holds',

    'evidence.preview.stays-here' =>
        'Staying here: {statements} statements of a kind the register does not take, and the {objects} files the statements are about.',

    'evidence.preview.what-private-means' =>
        'Private: only your workspace\'s members see it. Public: anyone does. The register holds each statement whole either way.',

    'evidence.preview.next-public' =>
        'next:  iz4 evidence preview {dir} --public=claim   to see what would show if the claims were public',

    'evidence.preview.next-private' =>
        'next:  iz4 evidence preview {dir}   to see it with everything private again',

    'evidence.preview.not-a-thing' =>
        '{wrong}: the things a statement can make public are {things}',

    'evidence.statement-needs-revision' =>
        'say which wording you reviewed: --revision, as iz4 promise inspect shows it',

    # The promise's words changed between the review and the statement.
    'evidence.revision-moved' =>
        '{id} has changed since {given}: it is now {now}. Read it again with iz4 promise inspect, then ask for the statement of what you read.',

    'evidence.uncommitted' =>
        '{file} has changes no commit holds: commit it first, so the statement declares words a revision really has',

    'evidence.statement-written' =>
        'The statement is in {file} (sha256 {sha256}). It is not signed.',

    'evidence.nothing-left' =>
        'Nothing has left this machine.',

    'evidence.verdict.verified' =>
        'Every bundle is well formed and signed by a key you trust.',

    'evidence.verdict.unverified' =>
        'Every bundle is well formed, but not every signature could be checked: an unchecked signature says nothing about who signed.',

    'evidence.verdict.rejected' =>
        'The pack is refused: {reasons}. Nothing in it counts until it is fixed.',

    'evidence.verdict.empty' =>
        'The pack holds no bundles: it establishes nothing.',

    'evidence.pack-refused' =>
        'the pack is refused ({reasons}): nothing in it counts. iz4 evidence verify says why.',

    'evidence.pack-does-not-name' =>
        'the pack says nothing about {which}',

    'evidence.which-revision' =>
        'the pack names {count} revisions of {which}: say which with --revision',

    'evidence.implemented-by' =>
        'Implemented by',

    'evidence.relied-on-by' =>
        'Relied on by',

    'evidence.no-visible-evidence' =>
        '  No visible evidence for this revision.',

    'evidence.other-revisions' =>
        '{count} statements in the pack are about other revisions of this promise: they say nothing of this one.',

    # Under the links: what each standing means, once.
    'evidence.standings-legend' =>
        'evidenced: signed and checked.  unchecked: reports a pass, signatures not checked.  failed: a check failed.  declared: no report.',

    'evidence.no-cosign' =>
        'signing and checking signatures need Cosign, and none is on the path (or in IZ4_COSIGN)',

    'evidence.untested-cosign' =>
        'Cosign {version} is not one iz4 has been tested with ({tested})',

    'evidence.sign-needs-key' =>
        'say which key signs: --key, a Cosign private key file',

    'evidence.no-such-key' =>
        'there is no key file at {key}',

    'evidence.sign-needs-yes' =>
        'signing needs a person to say yes: run it at a terminal, or give --yes',

    # Before signing: what the person is about to declare.
    'evidence.will-sign' =>
        'You are about to declare {id}, in these exact words, as its owner:',

    'evidence.what-it-says' =>
        'The signature says who declared it. It approves no change and says nothing about whether the software keeps it.',

    'evidence.sealed' =>
        'Cosign runs with the network shut away: nothing leaves this machine, and no public record is made.',

    'evidence.not-sealed' =>
        'Cosign is told of no service, so it has nobody to send to; bwrap is not here to shut the network away as well.',

    'evidence.sign-it' =>
        'Sign it? [y/N] ',

    'evidence.signed' =>
        'Signed {id}: bundle {bundle} is in {folder}.',

    # iz4 evidence send: the preview, a yes, then each statement sent.
    'evidence.send.will-send' =>
        'Nothing is sent yet. {destination} would receive these {count} statements, whole, private to your workspace:',

    'evidence.send.send-them' =>
        'Send them? [y/N] ',

    'evidence.send.needs-yes' =>
        'sending needs a person to say yes: run it at a terminal, or give --yes',

    'evidence.send.not-connected' =>
        'this project reports to no register yet: connect it with iz4 register --url=<reports URL>',

    'evidence.send.no-token' =>
        'no reporting token for {url}: save one with iz4 register --token=<token>',

    'evidence.send.not-sent' =>
        'Nothing was sent.',

    'evidence.send.nothing' =>
        'Nothing in this pack is a kind the register holds, so nothing was sent.',

    'evidence.send.received' =>
        '  ✓ {kind}  {speaks}  received',

    'evidence.send.again' =>
        '  ✓ {kind}  {speaks}  held already',

    'evidence.send.refused' =>
        '  ✗ {kind}  {speaks}  {why}',

    'evidence.send.all-there' =>
        '✓ All {count} statements are with {destination}, private to your workspace. Received is not accepted: nothing there says a claim is true.',

    'evidence.send.some-refused' =>
        '{refused} of {count} statements were not taken. The others are with {destination}, private to your workspace.',

    'evidence.send.next-public' =>
        'A person in your workspace decides, on {destination}, which parts anyone may see.',

    # Closes every verify screen.
    'evidence.never-more' =>
        'A signature says who made a statement; it never says the software keeps the promise.',

;

sub evidence-in-english(--> Hash) is export { %in-english }
