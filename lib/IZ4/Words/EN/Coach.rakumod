# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Coach;

# What iz4 says under the key 'coach.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    # The first question of a card, WHEN ('reach' in the code): the situation
    # a promise applies in.
    'coach.reach-question' =>
        'When does this apply? The situation, not the people.',

    # The second, ALWAYS, as a driver is asked it.
    'coach.always-question' =>
        'What must remain true there, whatever is rebuilt?',

    # The rewrite test, asked of an ALWAYS that could be a task, a step or a
    # mechanism: a process can name a plausible protected interest, so
    # PROTECTS alone does not catch it.
    'coach.rewrite-test' =>
        'Would this still need to be true if the implementation and the process were completely replaced? If not, it is a task or a mechanism, not an invariant.',

    # The golden test, the question at the heart of every coaching exchange.
    'coach.golden-test' =>
        'If the whole system were rewritten tomorrow, would we regret not telling the people and agents rebuilding it this?',

    # Said when nothing a person would lose comes to mind: the surest sign
    # of a constraint rather than an invariant.
    'coach.nothing-protected' =>
        'If nothing a person would lose comes to mind, this is probably a constraint for the README, not an invariant.',

    'coach.which-situations-exactly' =>
        'That covers a lot, and an invariant is only as clear as where it applies. Which situations exactly: which data, actions or moments?',

    'coach.say-a-little-more' =>
        'Say a little more: what exactly must remain true, and for whom?',

    'coach.that-restates-always' =>
        'That restates ALWAYS. What must not be defeated: which person, and what of theirs?',

    'coach.when-it-applies-what-is-true' =>
        'When {reach}: what must remain true, whatever is rebuilt?',

    'coach.the-reason-is-in-there' =>
        'It sounds like the reason is in there too. Keeping the invariant as: {claim}',

    'coach.still-reads-like-detail' =>
        'This still reads like detail rather than enduring intent. Nothing added: settle it with the project owner.',

    'coach.only-the-owner-can-say' =>
        'That depends on intent only the project owner can settle. Nothing added.',

    'coach.ask-the-owner' =>
        'That depends on product intent only the project owner can settle. Nothing added: ask them, then run \'iz4 add\' again.',

    'coach.how-it-is-done-today' =>
        'It sounds like {signal} is how it is done today.',

    'coach.what-if-it-is-replaced' =>
        'What must remain true if {signal} is replaced? (enter if nothing: then it stays out of IZ4)' ~ "\n" ~ '> ',

    'coach.leave-it-to-an-adr' =>
        'Then leave it out of IZ4: record {signal} in an ADR or the developer docs.',

    'coach.an-implementation-choice' =>
        'That sounds like an implementation choice rather than an invariant.',

    'coach.could-it-still-serve' =>
        'If {signal} were replaced tomorrow, could it still serve the same people and purpose? [y/n] ',

    'coach.probably-an-adr' =>
        'Then this probably doesn\'t belong in IZ4. Consider recording it in an ADR or developer documentation instead.',

    'coach.does-it-protect-something' =>
        'Does it protect something that must stay true whatever replaces it? Say what, or press enter to leave it out.' ~ "\n" ~ '> ',

    'coach.something-must-survive' =>
        'Then something about it must survive. What must remain true, whatever the technology? (enter to keep it as written)' ~ "\n" ~ '> ',

    'coach.a-requirement-for-today' =>
        'That reads like a requirement or setting for today\'s product, not enduring intent.',

    'coach.would-they-be-let-down' =>
        'Would {who} be let down if it changed? [y/n] ',

    'coach.pin-it-with-a-test' =>
        'Then it probably doesn\'t belong in IZ4: pin it with a test, or keep it in config or the README.',

    'coach.what-would-let-them-down' =>
        'What exactly would let them down? Say it as what must remain true (enter to keep it as written).' ~ "\n" ~ '> ',

    'coach.work-to-do' =>
        'That reads like work to do. IZ4 records what must stay true, not tasks: track it in your issues or plan.',

    'coach.a-lasting-truth' =>
        'Is there a lasting truth behind it? Say it, or press enter to leave it out.' ~ "\n" ~ '> ',

    'coach.not-for-iz4' =>
        'Then it probably doesn\'t belong in IZ4.',

    'coach.say-whose-what-or-leave' =>
        ' Say whose what, or press enter to leave it out.',

    'coach.keep-it-as-written' =>
        '(enter to keep it as written)',

    'coach.use-the-suggestion' =>
        '(enter to use the suggestion: {offer})',

    'coach.add-it-as' =>
        'Add it as {label}? [Y/n] ',

    'coach.the-promise-named' =>
        'PROMISE {name}',

    'coach.a-promise' =>
        'a promise',

    'coach.the-people-it-is-for' =>
        'the people this is for',

    # Where something that is not a promise belongs instead.
    'coach.in-an-adr' =>
        'ADR or developer documentation',

    'coach.in-tests-or-config' =>
        'tests, config or the README',

    'coach.in-issues' =>
        'issues or a plan',

    'coach.in-the-docs' =>
        'the README, tests or developer documentation',

    'coach.in-the-readme' =>
        'the README',

    # The third, PROTECTS: the human interest, as whose what.
    'coach.protects-question' =>
        'What must not be defeated? Say whose what: a person or people, and the thing of theirs at stake.',

    'coach.what-it-protects.protects' =>
        'PROTECTS: {protects-question}',

    # Within what-it-protects.
    'coach.what-it-protects.enter-to-use-the' =>
        "\n" ~ '(enter to use the suggestion: {hint})',

;

sub coach-in-english(--> Hash) is export { %in-english }
