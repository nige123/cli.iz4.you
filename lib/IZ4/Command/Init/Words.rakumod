# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 init' says, in its own words.  The sentences live here, apart
# from the logic that chooses them, so they can be read and rewritten as
# writing: lib/IZ4/Command/Init.rakumod asks the questions and decides which
# one is said.  A sentence with something in it is a sub named for the
# moment it is said; a sentence that never changes is a constant.
unit module IZ4::Command::Init::Words;

# ------------------------------------------------------------ before the questions

constant ALREADY-AN-IZ4   is export = "IZ4 already exists here; not overwriting. 'iz4 status' shows where it stands.";
constant NO-LONGER-DRAFTS is export =
    "init no longer drafts a specification from the repository; after init, 'iz4 suggest' proposes a few candidate invariants";

sub starting-the-iz4-for(Str $project --> Str) is export { "iz4 init: starting the IZ4 for $project" }

#| One breath on what is about to happen, so the questions arrive with their reason.
constant WHAT-INIT-DOES is export =
    'An IZ4 says what this software is for, who it is for, and the few promises that must stay true as it changes. '
    ~ 'Two answers start it, in your own words; the file is plain text, kept beside the code, and yours to edit.';

# ------------------------------------------------------------ the two answers

constant TWO-ANSWERS-NEEDED is export =
    "iz4 init needs two answers: what this is for, and who it is for.\n"
    ~ "On a terminal it asks; in a script pass --for-what=... --for-who=...";

constant ASK-WHAT-IT-IS-FOR is export = "Step 1 of 3. What is this for?\n> ";
constant ASK-WHO-IT-IS-FOR  is export = "Step 2 of 3. Who is it for?\n> ";
constant WHAT-IT-IS-FOR     is export = 'what it is for';
constant WHO-IT-IS-FOR      is export = 'who it is for';

constant PICKING-UP     is export = 'Picking up where you stopped: your answers so far are below.';
constant THIS-IS-FOR    is export = 'Step 1 of 3. This is for:';
constant LOOKS-LIKE     is export = 'Step 1 of 3. It looks like this is for:';
constant AND-IT-IS-FOR  is export = 'Step 2 of 3. And it is for:';
constant NO-DRAFT       is export = 'No draft came back, so two questions instead.';
constant ADD-ONE-NOW    is export = 'Add an invariant now? [Y/n] ';

sub the-driver-is-installed(%driver --> Str) is export {
    "321 {%driver<version>} installed at {%driver<path>}: it is how iz4 reaches the agent you already use.";
}

sub reading-with(Str $agent --> Str) is export { "Reading this repository with $agent to draft the IZ4 with you ..." }

# ------------------------------------------------------------ the domain

constant STEP-THREE      is export = 'Step 3 of 3. ';
constant NO-DOMAIN-GIVEN is export = 'no domain given';
constant A-DOMAIN-LIKE   is export = 'A domain, like honeywillow.com.';

sub cannot-be-the-domain(Str $domain, Str $why --> Str) is export { "'$domain' cannot be this project's domain: $why" }
sub cannot-be-used(Str $answer, Str $why --> Str)        is export { "'$answer' cannot be used: $why" }

sub the-domain-is-needed($guess --> Str) is export {
    "iz4 init needs the domain your project answers for, which its invariants are named under: --namespace=your.domain"
        ~ ($guess ?? " (perhaps $guess)" !! '');
}

sub which-domain-does-it-answer-for(Str $step --> Str) is export {
    "{$step}Which domain does this project answer for? Its invariants are named under it, like honeywillow.com.";
}

sub which-domain($guess --> Str) is export { "Which domain?" ~ ($guess ?? " [$guess]" !! '') ~ "\n> " }

# ------------------------------------------------------------ what is now in place

sub created(Str $file, Str $domain --> Str) is export { "  ✓ Created $file for $domain." }
sub installed(Str $what, Str $how --> Str)   is export { "  ✓ $what: $how" }

sub entry-points-not-installed(Str $why --> Str) is export { "agent entry points not installed: $why" }

sub the-commit-hook-is(Str $state --> Str) is export {
    "  ✓ Commit hook: $state. When a commit changes what this software promises, it asks you about it there and then.";
}

sub the-commit-hook-left-alone(Str $why --> Str) is export { "  · Commit hook left alone: $why" }

# ------------------------------------------------------------ what every IZ4 carries

constant WHAT-EVERY-IZ4-CARRIES is export = 'What every IZ4 carries';
constant THE-FOUNDATION-FIRST   is export = 'The foundation, word for word, beginning with Invariant Zero: humans first.';
constant YOUR-OWN-PROMISES      is export =
    'Your own promises say when they apply (WHEN), what must remain true (ALWAYS), whose what they protect (PROTECTS), '
    ~ 'what a change to them requires and how they are checked.';

constant WHAT-COMES-NEXT is export = (
    'add'            => 'one promise, one question at a time',
    'establish NAME' => 'when a promise is agreed: a change to it then waits for your yes',
    'foundation'     => 'the words every IZ4 carries',
);
