# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Suggest;

# What iz4 says under the key 'suggest.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'suggest.agent-is-looking' =>
        'your agent ({agent}) is looking for candidate invariants',

    'suggest.suggestion-failed' =>
        'agent suggestion failed: {why}; nothing was added',

    'suggest.could-not-ask' =>
        'The agent could not be asked ({why}), so one question at a time instead.',

    'suggest.a-few-candidates' =>
        'a few candidates, for you to decide',

    'suggest.ideas-to-think-with' =>
        '{name}, ideas to think with',

    'suggest.none-is-added' =>
        '{intro} None is added for you.',

    'suggest.take-the-ones-that-fit' =>
        'lists them by name; take the ones that fit',

    'suggest.start-an-iz4-first' =>
        'start an IZ4, then add the ones that fit',

    'suggest.add-from' =>
        'iz4 add from {word}',

    'suggest.nothing-stood-out' =>
        'Nothing stood out as enduring intent. That is a fine answer; \'iz4 add\' when something does.',

    'suggest.analysed' =>
        'Analysed repository.',

    'suggest.showing-the-strongest' =>
        'Showing the strongest {strong} and {possible}: fewer, stronger invariants beat apparent completeness.',

    # Said beside a draft that still runs long, so the person cuts it rather
    # than keeping words nobody will read.
    'suggest.long-note' =>
        'That is {words} words, which is long to read before every change. Say it shorter if you keep it.',

    'suggest.strong-candidate' =>
        '' ~ "\n" ~ 'Strong candidate: {text}',

    'suggest.possible-candidate' =>
        '' ~ "\n" ~ 'Possible, needs your intent: {text}',

    'suggest.it-applies-when-line' =>
        '  WHEN: {when}',

    'suggest.it-protects-line' =>
        '  PROTECTS: {protects}',

    'suggest.strongest-first' =>
        'Let\'s review the strongest one first.',

    # The choice under a draft card.  Adding takes a letter: Enter alone
    # asks again.
    'suggest.what-now' =>
        'a add it  ·  e edit it in your editor  ·  n leave it  ·  q stop: ',

    'suggest.choose-a-letter' =>
        'Type a, e, n or q.',

    # Shown in place of a field the draft leaves empty.
    'suggest.draft-empty' =>
        '(empty)',

    'suggest.draft-needs' =>
        'A promise needs {fields} before it can go in: e edits it.',

    'suggest.coach-doubts' =>
        'The coach doubts it: {why}. Yours to judge.',

    'suggest.not-added-yet' =>
        'Not added yet: {why}. e edits it, n leaves it.',

    # The help at the top of the file a person edits a draft in.  Each line
    # becomes a comment, which is ignored when it is read back.
    'suggest.draft-help' =>
        'A promise for your IZ4, drafted by an agent: the words are yours to change.' ~ "\n" ~ 'NAME is a few words joined by hyphens; the project\'s domain is added to it.' ~ "\n" ~ 'A field carries on over the lines under it. Save and close to come back.',

    'suggest.give-it-a-test' =>
        'give what you added its test',

    # How each pack is introduced and closed, by the word a person types.
    'suggest.pack-words.seven-promises-most-software' =>
        'Seven promises most software people pay for should keep.',

    # Within pack-words().
    'suggest.pack-words.a-promise-you-keep' =>
        'A promise you keep is worth more than seven you copied.',

    # Within pack-words().
    'suggest.pack-words.four-promises-for-software' =>
        'Four promises for software that puts agents to work for people.',

    # Within pack-words().
    'suggest.pack-words.a-promise-you-keep-2' =>
        'A promise you keep is worth more than four you copied.',

    'suggest.when-then' =>
        'When {card}, {card-always}.',

    'suggest.it-protects' =>
        'It protects {card}.',

    'suggest.found-so-many' =>
        'I found {strong} strong candidate invariant{strong-b} and {possible} thing{possible-b} that may depend on product intent.',

    'suggest.left-out' =>
        'Left out {left-out} as implementation or not IZ4 (for example: {example}).',

    'suggest.only-you-can-say' =>
        'Only you can say: {question}',

    'suggest.nothing-was-added.nothing-was-added-review' =>
        'Nothing was added. Review them on a terminal with \'iz4 suggest\', or add one with \'iz4 add\'.',

    # Within nothing-was-added.
    'suggest.nothing-was-added.nothing-was-added-run' =>
        'Nothing was added. Run \'iz4 init\' first, then \'iz4 suggest\' again.',

    'suggest.draft-heading.strong' =>
        '{at} of {of}, a strong candidate, as the agent drafted it:',

    # Within draft-heading.
    'suggest.draft-heading.possible' =>
        '{at} of {of}, possible: it depends on what you intend.',

    'suggest.how-it-went' =>
        'Added {added}, left out {left-out}, not reached {not-reached}. What went in is exploring: its words are yours to change.',

;

sub suggest-in-english(--> Hash) is export { %in-english }
