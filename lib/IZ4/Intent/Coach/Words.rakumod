# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the coach asks and says, in its own words, while a person finds a
# promise: the three questions of a card, the challenges it raises, and
# where something that is not a promise belongs instead.  The same
# questions answer a driver as iz4-draft/1 (lib/IZ4/Agents/Machine.rakumod),
# so each is written once, here.  The sentences live apart from the logic
# that chooses them: lib/IZ4/Intent/Coach.rakumod.  This module uses
# nothing of iz4's own.
unit module IZ4::Intent::Coach::Words;

# ------------------------------------------------------------ the questions of a card

#| The first question of a card, WHEN ('reach' in the code): the situation
#| a promise applies in.
constant REACH-QUESTION is export = 'When does this apply? The situation, not the people.';

#| The second, ALWAYS, as a driver is asked it.
constant ALWAYS-QUESTION is export = 'What must remain true there, whatever is rebuilt?';

#| The third, PROTECTS: the human interest, as whose what.
constant PROTECTS-QUESTION is export = 'What must not be defeated? Say whose what: a person or people, and the thing of theirs at stake.';

#| The rewrite test, asked of an ALWAYS that could be a task, a step or a
#| mechanism: a process can name a plausible protected interest, so
#| PROTECTS alone does not catch it.
constant REWRITE-TEST is export =
    'Would this still need to be true if the implementation and the process were completely replaced? If not, it is a task or a mechanism, not an invariant.';

#| The golden test, the question at the heart of every coaching exchange.
constant GOLDEN-TEST is export =
    'If the whole system were rewritten tomorrow, would we regret not '
    ~ 'telling the people and agents rebuilding it this?';

#| Said when nothing a person would lose comes to mind: the surest sign
#| of a constraint rather than an invariant.
constant NOTHING-PROTECTED is export = 'If nothing a person would lose comes to mind, this is probably a constraint for the README, not an invariant.';

# ------------------------------------------------------------ what the coach and a driver both hear

constant WHICH-SITUATIONS-EXACTLY is export =
    'That covers a lot, and an invariant is only as clear as where it applies. Which situations exactly: which data, actions or moments?';

constant SAY-A-LITTLE-MORE    is export = 'Say a little more: what exactly must remain true, and for whom?';
constant THAT-RESTATES-ALWAYS is export = 'That restates ALWAYS. What must not be defeated: which person, and what of theirs?';

# ------------------------------------------------------------ the coach's conversation

sub when-it-applies-what-is-true($reach --> Str) is export { "When $reach: what must remain true, whatever is rebuilt?" }
sub the-reason-is-in-there($claim --> Str)       is export { "It sounds like the reason is in there too. Keeping the invariant as: $claim" }

constant STILL-READS-LIKE-DETAIL is export =
    'This still reads like detail rather than enduring intent. Nothing added: settle it with the project owner.';
constant ONLY-THE-OWNER-CAN-SAY is export = 'That depends on intent only the project owner can settle. Nothing added.';
constant ASK-THE-OWNER          is export =
    "That depends on product intent only the project owner can settle. Nothing added: ask them, then run 'iz4 add' again.";

sub how-it-is-done-today($signal --> Str) is export { "It sounds like $signal is how it is done today." }

sub what-if-it-is-replaced($signal --> Str) is export {
    "What must remain true if $signal is replaced? (enter if nothing: then it stays out of IZ4)\n> ";
}

sub leave-it-to-an-adr($signal --> Str) is export {
    "Then leave it out of IZ4: record $signal in an ADR or the developer docs.";
}

constant AN-IMPLEMENTATION-CHOICE is export = 'That sounds like an implementation choice rather than an invariant.';

sub could-it-still-serve($signal --> Str) is export {
    "If $signal were replaced tomorrow, could it still serve the same people and purpose? [y/n] ";
}

constant PROBABLY-AN-ADR is export =
    "Then this probably doesn't belong in IZ4. Consider recording it in an ADR or developer documentation instead.";
constant DOES-IT-PROTECT-SOMETHING is export =
    "Does it protect something that must stay true whatever replaces it? Say what, or press enter to leave it out.\n> ";
constant SOMETHING-MUST-SURVIVE is export =
    "Then something about it must survive. What must remain true, whatever the technology? (enter to keep it as written)\n> ";

constant A-REQUIREMENT-FOR-TODAY is export = "That reads like a requirement or setting for today's product, not enduring intent.";

sub would-they-be-let-down($who --> Str) is export { "Would $who be let down if it changed? [y/n] " }

constant PIN-IT-WITH-A-TEST       is export = "Then it probably doesn't belong in IZ4: pin it with a test, or keep it in config or the README.";
constant WHAT-WOULD-LET-THEM-DOWN is export =
    "What exactly would let them down? Say it as what must remain true (enter to keep it as written).\n> ";

constant WORK-TO-DO      is export = 'That reads like work to do. IZ4 records what must stay true, not tasks: track it in your issues or plan.';
constant A-LASTING-TRUTH is export = "Is there a lasting truth behind it? Say it, or press enter to leave it out.\n> ";
constant NOT-FOR-IZ4     is export = "Then it probably doesn't belong in IZ4.";

constant SAY-WHOSE-WHAT-OR-LEAVE is export = ' Say whose what, or press enter to leave it out.';
constant KEEP-IT-AS-WRITTEN      is export = '(enter to keep it as written)';

sub what-it-protects($hint --> Str) is export {
    "PROTECTS: {PROTECTS-QUESTION}" ~ ($hint ne '' ?? "\n(enter to use the suggestion: $hint)" !! '') ~ "\n> ";
}

sub use-the-suggestion($offer --> Str) is export { "(enter to use the suggestion: $offer)" }

sub the-card-to-confirm($reach, $always, $protects --> List) is export {
    ("WHEN      $reach", "ALWAYS    $always", "PROTECTS  $protects");
}

sub add-it-as($label --> Str)        is export { "Add it as $label? [Y/n] " }
sub the-promise-named($name --> Str) is export { "PROMISE $name" }
constant A-PROMISE            is export = 'a promise';
constant THE-PEOPLE-IT-IS-FOR is export = 'the people this is for';

#| Where something that is not a promise belongs instead.
constant IN-AN-ADR          is export = 'ADR or developer documentation';
constant IN-TESTS-OR-CONFIG is export = 'tests, config or the README';
constant IN-ISSUES          is export = 'issues or a plan';
constant IN-THE-DOCS        is export = 'the README, tests or developer documentation';
constant IN-THE-README      is export = 'the README';
