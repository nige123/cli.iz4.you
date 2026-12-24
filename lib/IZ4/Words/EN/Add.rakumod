# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Add;

# What iz4 says under the key 'add.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'add.one-promise-at-a-time' =>
        'one promise, a question at a time',

    'add.what-is-this-for' =>
        'what is this for?',

    'add.who-is-this-for' =>
        'who is this for?',

    'add.coached-on-a-terminal' =>
        'iz4 add coaches you on a terminal; in a script use:' ~ "\n" ~ '  iz4 add promise \'what must remain true\' --when=\'the situation it applies in\' --protects=\'whose what it protects\' --name=a-few-words [--established]',

    'add.needs-the-answer' =>
        'iz4 add {kind} needs the answer: {question}',

    'add.set-heading' =>
        '  ✓ Set {heading}.',

    'add.unknown-kind' =>
        'unknown kind \'{kind}\'; IZ4 holds promise, for-what and for-who',

    'add.nothing-added' =>
        '  · Nothing added.',

    'add.intention-recorded' =>
        '  Your intention is recorded. A test that names it is what checks it.',

    'add.a-test-that-names-it' =>
        'a test that would fail if it stopped being true',

    'add.its-test' =>
        'iz4 test {short}',

    'add.then-establish' =>
        'then:  iz4 establish {short}   (when its words are agreed)',

    'add.added-while-coached' =>
        '  ✓ Added PROMISE {id} to {file}, exploring: anyone may change its words while it settles.',

    'add.say-when-it-applies' =>
        'not added: say when it applies with --when=\'the situation\', as WHEN is the first field of a promise',

    'add.say-whose-what' =>
        'not added: say whose what it protects with --protects=\'a customer\'s money\', as PROTECTS is the third field. {nothing-protected}',

    'add.not-added' =>
        'not added: {why}' ~ "\n" ~ '(--force adds it anyway, if you have judged that it must remain true)',

    'add.protects-restates-always' =>
        'not added: PROTECTS restates ALWAYS. What must not be defeated: which person, and what of theirs?' ~ "\n" ~ '(--force adds it anyway)',

    'add.that-is-this-iz4' =>
        'that is this IZ4: a promise is taken from another file or a pack',

    'add.holds-no-promise' =>
        '  It holds no promise of its own.',

    'add.none-is-added' =>
        'None is added until you name one. It arrives under your own domain, exploring, and its words are yours to change.',

    'add.copied-in-from' =>
        'Its words are those of {origin}, copied in. From here they are yours: nothing ties this IZ4 to where they came from.',

    'add.no-iz4-at' =>
        'no IZ4 at {source}: give the path to an IZ4, a directory that holds one, or a pack (saas, sovereignty)',

    'add.does-not-read' =>
        '{theirs} does not read as an IZ4, so nothing can be taken from it: iz4 check --file={theirs} says why',

    'add.the-iz4-at' =>
        'the IZ4 at {theirs}',

    'add.added' =>
        '  ✓ Added PROMISE {id}, {established-or-exploring}.',

    'add.how-it-is-held.a-change-to-its' =>
        'A change to its words waits for your yes, and a failing linked test holds the commit.',

    # Within how-it-is-held.
    'add.how-it-is-held.anyone-may-change-its' =>
        'Anyone may change its words while it settles, and a failing linked test warns.',

    # What the coach would say about a candidate of each kind.
    'add.not-an-invariant.that-sounds-like-an' =>
        'that sounds like an implementation choice ({signal}), not an invariant. If it were replaced tomorrow, could it still serve the same people and purpose? If so, record it in an ADR or developer docs instead.',

    # Within not-an-invariant.
    'add.not-an-invariant.sounds-like-how-it' =>
        '{signal} sounds like how it is done today. What must remain true if it is replaced? Add that instead.',

    # Within not-an-invariant.
    'add.not-an-invariant.that-reads-like-a' =>
        'that reads like a requirement or setting ({signal}), not enduring intent. Pin it with a test, or say what would let people down if it changed.',

    # Within not-an-invariant.
    'add.not-an-invariant.that-reads-like-work' =>
        'that reads like work to do. Track it in your issues; IZ4 records what must stay true.',

    'add.holds-no-promise-named' =>
        '{label} holds no promise named {which}. It holds: {offered}',

    # The starter packs, by the word a person types and the name they are read out by.
    'add.pack-name.the-saas-essentials-pack' =>
        'the SaaS Essentials pack',

    # Within pack-name().
    'add.pack-name.the-human-sovereignty-pack' =>
        'the Human Sovereignty pack',

    # How many promises a pack holds, and its name.
    'add.promises-in' => %(
        one   => '{n} promise in {label}',
        other => '{n} promises in {label}',
    ),

;

sub add-in-english(--> Hash) is export { %in-english }
