# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Intent;

# What iz4 says under the key 'intent.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    # Why a name cannot be used, as identity-problem says it.
    'intent.name-is-empty' =>
        'it is empty',

    'intent.name-has-a-space' =>
        'it has a space in it',

    'intent.names-are-lower-case' =>
        'names are lower case',

    'intent.name-is-too-long' =>
        'it is longer than 253 characters',

    'intent.a-dot-needs-labels' =>
        'a dot must have a label on both sides',

    'intent.a-label-is-too-long' =>
        'a label is at most 63 characters',

    'intent.name-and-domain' =>
        'it needs a name and a domain, like owner-adjusted.honeywillow.com',

    'intent.ends-in-a-domain' =>
        'it must end in a domain, and the last part of a domain has a letter in it',

    'intent.a-number-is-not-a-name' =>
        'its first part is the invariant\'s own name, and a number is not a name: use a word or two',

    'intent.a-character-names-cannot-use' =>
        '\'{char}\' cannot be used: a name is made of a-z, 0-9, hyphens and dots',

    'intent.a-label-with-a-hyphen-at-its-end' =>
        'a label cannot begin or end with a hyphen (\'{label}\')',

    'intent.restore-the-foundation' =>
        'iz4 foundation restore',

    'intent.the-foundation-word-for-word' =>
        'the foundation: in the file word for word (sha256 {digest})',

    'intent.the-foundation-is-altered' =>
        'the foundation is missing or altered - \'iz4 foundation restore\' writes it back',

    'intent.invisible-character' =>
        'delete the character; retype the line if you cannot see where it is',

    'intent.in-an-earlier-form' =>
        'run \'iz4 migrate\' under iz4 {last}, then come back to this version',

    'intent.does-not-begin-as-an-iz4.start-over-iz-init' =>
        'start over: \'iz4 init\' asks what and who this is for',

    # Within does-not-begin-as-an-iz4.
    'intent.does-not-begin-as-an-iz4.put-iz-your-domain' =>
        'put \'IZ4 your.domain\' alone on the first line',

    'intent.not-a-domain' =>
        'write the domain your project answers for after IZ4 on line {line}, like \'IZ4 honeywillow.com\'',

    'intent.unknown-block' =>
        'move \'{words}\' (line {line}) out of the IZ4, or rewrite it as a promise if it must remain true',

    'intent.a-stray-line' =>
        'join the text on line {line} to the field above it without a blank line, or delete it',

    'intent.adds-the-for-what' =>
        'iz4 add for-what "what it is for"',

    'intent.adds-the-for-who' =>
        'iz4 add for-who "who it is for"',

    'intent.duplicate-question' =>
        'merge the {kind}? on line {line} into the one on line {first}, then delete it',

    'intent.question-without-its-mark' =>
        'add the ? after {kind} on line {line}',

    'intent.a-field-without-a-heading' =>
        'put the promise\'s heading, like \'PROMISE charged-once.{domain}\', alone on a line above line {line}',

    'intent.duplicate-field' =>
        'merge the {label} on line {line} into the one on line {first}, then delete it',

    'intent.a-list-inside-a-list' =>
        'make the item on line {line} a dashed line at the same indent as the others, or join it to the item above',

    'intent.an-empty-item' =>
        'write the item\'s words after the dash on line {line}, or delete the line',

    'intent.words-and-a-list' =>
        'move the words on line {line} into the list as its first item, or make the list one statement',

    'intent.an-empty-field' =>
        'write the words after {label} on line {line}, or a dashed list under it',

    'intent.when-is-a-list' =>
        'write WHEN on line {line} as one sentence, like \'a payment is attempted, whether for the first time or as a retry\'',

    'intent.changes-require-is-a-list' =>
        'keep one of the values on line {line} and delete the rest',

    'intent.fields-missing.has-no-every-promise' =>
        '{name} has no {missing}: every promise says when it applies (WHEN), what must remain true (ALWAYS), ',

    # Within fields-missing.
    'intent.fields-missing.add-under-on-line' =>
        'add {missing} under {name} on line {line}',

    'intent.fields-out-of-order' =>
        'reorder the fields of {name} on line {line}',

    'intent.an-unknown-change' =>
        'write exactly one of: \'{free}\', \'{signed}\' (the foundation alone has \'{foundation}\')',

    'intent.an-unknown-check' =>
        'write exactly \'{warn}\' or \'{block}\' (the foundation alone adds \'{canon}\')',

    'intent.checks-do-not-follow.checked-with-of-does' =>
        'CHECKED WITH of {name} does not follow from its CHANGES REQUIRE: \'{change}\' is checked with ',

    # Within checks-do-not-follow.
    'intent.checks-do-not-follow.a-test-cannot-hold' =>
        ' (a test cannot hold what the words are free to redefine)',

    # Within checks-do-not-follow.
    'intent.checks-do-not-follow.write-checked-with-on' =>
        'write CHECKED WITH on line {line} as {what-follows}',

    'intent.a-change-only-the-foundation-has' =>
        'write \'{signed}\' or \'{free}\' on line {line}',

    'intent.a-check-only-the-foundation-has' =>
        'delete that line; a project promise is checked with its linked tests',

    'intent.not-the-whole-name' =>
        'write the heading on line {line} as \'{kind} {name}.{domain}\'',

    'intent.not-a-name' =>
        'rename the promise on line {line}: lower-case words joined by hyphens, then your project\'s domain',

    'intent.a-name-the-foundation-keeps' =>
        'rename the promise on line {line} under your project\'s own domain',

    'intent.a-duplicate-promise' =>
        'give the promise on line {line} a name of its own',

    'intent.a-withdrawn-name' =>
        'give the promise on line {line} a new name; if this is the withdrawn promise coming back unchanged, delete its \'was withdrawn\' comment',

    'intent.the-foundation-is-missing' =>
        'the foundation is missing: every IZ4 carries {missing} word for word ',

    'intent.not-a-foundation-name' =>
        'write the heading on line {line} as \'PROMISE {name}\', or restore the foundation with \'iz4 foundation restore\'',

    'intent.the-foundation-was-edited' =>
        '{name} is part of the foundation and must read exactly as it does in every IZ4, its CHANGES REQUIRE and CHECKED WITH included; ',

    # A file without its first answer.
    'intent.missing-for-what' =>
        'missing IS FOR WHAT?: what is this system for?',

    'intent.missing-for-who' =>
        'missing IS FOR WHO?: who is this system for?',

    # One of the two questions is there with no answer under it.
    'intent.empty-question' =>
        '{kind} is empty',

    'intent.foundation-under-a-promise-heading' =>
        '{name} is part of the foundation and is written under a FOUNDATION heading, not PROMISE (\'iz4 foundation restore\' puts it back)',

    'intent.a-duplicate-foundation-card' =>
        'duplicate {name} (first at line {first})',

;

sub intent-in-english(--> Hash) is export { %in-english }
