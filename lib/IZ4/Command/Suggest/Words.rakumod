# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 suggest' says, in its own words.  The sentences live here, apart
# from the logic that chooses them: lib/IZ4/Command/Suggest.rakumod asks an
# agent, or reads a pack, and decides which one is said.  A sentence with
# something in it is a sub named for the moment it is said; a sentence that
# never changes is a constant.
unit module IZ4::Command::Suggest::Words;

use IZ4::CLI::Talk;

# ------------------------------------------------------------ asking an agent

sub agent-is-looking(Str $agent --> Str) is export { "your agent ($agent) is looking for candidate invariants" }
sub suggestion-failed(Str $why --> Str)  is export { "agent suggestion failed: $why; nothing was added" }

sub could-not-ask(Str $why --> Str) is export {
    "The agent could not be asked ($why), so one question at a time instead.";
}

constant A-FEW-CANDIDATES is export = 'a few candidates, for you to decide';

# ------------------------------------------------------------ a starter pack

#| How each pack is introduced and closed, by the word a person types.
constant PACK-WORDS is export = %(
    saas        => %( intro   => 'Seven promises most software people pay for should keep.',
                      closing => 'A promise you keep is worth more than seven you copied.' ),
    sovereignty => %( intro   => 'Four promises for software that puts agents to work for people.',
                      closing => 'A promise you keep is worth more than four you copied.' ),
);

sub ideas-to-think-with(Str $name --> Str) is export { "$name, ideas to think with" }
sub none-is-added(Str $intro --> Str)       is export { "$intro None is added for you." }
sub when-then(%card --> Str)                is export { "When {%card<when>}, {%card<always>}." }
sub it-protects(%card --> Str)              is export { "It protects {%card<protects>}." }

constant TAKE-THE-ONES-THAT-FIT is export = 'lists them by name; take the ones that fit';
constant START-AN-IZ4-FIRST     is export = 'start an IZ4, then add the ones that fit';

sub add-from(Str $word --> Str) is export { "iz4 add from $word" }

# ------------------------------------------------------------ what an agent found

constant NOTHING-STOOD-OUT is export = "Nothing stood out as enduring intent. That is a fine answer; 'iz4 add' when something does.";
constant ANALYSED          is export = 'Analysed repository.';

sub found-so-many(Int $strong, Int $possible --> Str) is export {
    "I found $strong strong candidate invariant{s-for($strong)} and $possible "
        ~ "thing{s-for($possible)} that may depend on product intent.";
}

sub showing-the-strongest(Int $strong, Int $possible --> Str) is export {
    "Showing the strongest $strong and $possible: fewer, stronger invariants beat apparent completeness.";
}

sub left-out(Int $left-out, $example --> Str) is export {
    "Left out $left-out as implementation or not IZ4 (for example: $example).";
}

#| Said beside a draft that still runs long, so the person cuts it rather
#| than keeping words nobody will read.
sub long-note(Int $words --> Str) is export {
    "That is $words words, which is long to read before every change. Say it shorter if you keep it.";
}

sub strong-candidate(Str $text --> Str)    is export { "\nStrong candidate: $text" }
sub possible-candidate(Str $text --> Str)  is export { "\nPossible, needs your intent: $text" }
sub it-protects-line(Str $because --> Str) is export { "  PROTECTS: $because" }
sub only-you-can-say(Str $question --> Str) is export { "Only you can say: $question" }

sub nothing-was-added(Bool :$there-is-an-iz4 --> Str) is export {
    $there-is-an-iz4
        ?? "Nothing was added. Review them on a terminal with 'iz4 suggest', or add one with 'iz4 add'."
        !! "Nothing was added. Run 'iz4 init' first, then 'iz4 suggest' again.";
}

constant STRONGEST-FIRST is export = "Let's review the strongest one first.";
constant CONSIDER-IT     is export = 'Consider it?';
constant GIVE-IT-A-TEST  is export = 'give what you added its test';

sub candidate-line(Str $kind, Str $text --> Str) is export { $kind eq 'strong' ?? "Candidate: $text" !! "Possible: $text" }

sub how-it-went(Int $added, Int $left-out, Int $not-reached --> Str) is export {
    "Added $added, left out $left-out, not reached $not-reached. What went in is in your words.";
}
