# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Init;

# What iz4 says under the key 'init.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'init.already-an-iz4' =>
        'IZ4 already exists here; not overwriting. \'iz4 status\' shows where it stands.',

    'init.no-longer-drafts' =>
        'init no longer drafts a specification from the repository; after init, \'iz4 suggest\' proposes a few candidate invariants',

    'init.starting-the-iz4-for' =>
        'iz4 init: starting the IZ4 for {project}',

    # One breath on what is about to happen, so the questions arrive with their reason.
    'init.what-init-does' =>
        'An IZ4 says what this software is for, who it is for, and the few promises that must stay true as it changes. Two answers start it, in your own words; the file is plain text, kept beside the code, and yours to edit.',

    'init.two-answers-needed' =>
        'iz4 init needs two answers: what this is for, and who it is for.' ~ "\n" ~ 'On a terminal it asks; in a script pass --for-what=... --for-who=...',

    'init.ask-what-it-is-for' =>
        'Step 1 of 3. What is this for?' ~ "\n" ~ '> ',

    'init.ask-who-it-is-for' =>
        'Step 2 of 3. Who is it for?' ~ "\n" ~ '> ',

    'init.what-it-is-for' =>
        'what it is for',

    'init.who-it-is-for' =>
        'who it is for',

    'init.picking-up' =>
        'Picking up where you stopped: your answers so far are below.',

    'init.this-is-for' =>
        'Step 1 of 3. This is for:',

    'init.looks-like' =>
        'Step 1 of 3. It looks like this is for:',

    'init.and-it-is-for' =>
        'Step 2 of 3. And it is for:',

    'init.no-draft' =>
        'No draft came back, so two questions instead.',

    'init.add-one-now' =>
        'Add an invariant now? [Y/n] ',

    'init.reading-with' =>
        'Reading this repository with {agent} to draft the IZ4 with you ...',

    'init.step-three' =>
        'Step 3 of 3. ',

    'init.no-domain-given' =>
        'no domain given',

    'init.a-domain-like' =>
        'A domain, like honeywillow.com.',

    'init.cannot-be-the-domain' =>
        '\'{domain}\' cannot be this project\'s domain: {why}',

    'init.cannot-be-used' =>
        '\'{answer}\' cannot be used: {why}',

    'init.which-domain-does-it-answer-for' =>
        '{step}Which domain does this project answer for? Its invariants are named under it, like honeywillow.com.',

    'init.created' =>
        '  ✓ Created {file} for {domain}.',

    'init.entry-points-not-installed' =>
        'agent entry points not installed: {why}',

    'init.the-commit-hook-is' =>
        '  ✓ Commit hook: {state}. When a commit changes what this software promises, it asks you about it there and then.',

    'init.the-commit-hook-left-alone' =>
        '  · Commit hook left alone: {why}',

    'init.what-every-iz4-carries' =>
        'What every IZ4 carries',

    'init.the-foundation-first' =>
        'The foundation, word for word, beginning with Invariant Zero: humans first.',

    'init.your-own-promises' =>
        'Your own promises say when they apply (WHEN), what must remain true (ALWAYS), whose what they protect (PROTECTS), what a change to them requires and how they are checked.',

    'init.the-driver-is-installed' =>
        '321 {driver} installed at {driver-path}: it is how iz4 reaches the agent you already use.',

    'init.the-domain-is-needed.iz-init-needs-the' =>
        'iz4 init needs the domain your project answers for, which its invariants are named under: --namespace=your.domain',

    # Within the-domain-is-needed.
    'init.the-domain-is-needed.perhaps' =>
        ' (perhaps {guess})',

    'init.which-domain' =>
        'Which domain?',

    'init.what-comes-next.one-promise-one-question' =>
        'one promise, one question at a time',

    # Within what-comes-next().
    'init.what-comes-next.when-a-promise-is' =>
        'when a promise is agreed: a change to it then waits for your yes',

    # Within what-comes-next().
    'init.what-comes-next.the-words-every-iz' =>
        'the words every IZ4 carries',

;

sub init-in-english(--> Hash) is export { %in-english }
