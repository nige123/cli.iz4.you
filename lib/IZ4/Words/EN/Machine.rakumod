# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Machine;

# What iz4 says under the key 'machine.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'machine.the-context-proves-nothing' =>
        'this context proves neither that an agent read it nor that the work conforms to it',

    'machine.no-iz4-governs-this' =>
        'no IZ4 governs this location',

    'machine.nothing-was-checked' =>
        'there is no IZ4 here, so nothing was checked',

    'machine.it-changes-the-intent' =>
        'this action changes {what}, which records what the project\'s owner decided must remain true; only a person who owns the project can agree to that',

    'machine.the-action-would' =>
        'the action would {operation} {what}',

    'machine.agree-once-it-exists' =>
        'make the change, then let a person run \'iz4 approve\' on it; \'iz4 check change\' shows exactly what it alters',

    'machine.the-content-was-not-examined' =>
        'the content of the change was not examined; check change does that once the change exists',

    'machine.weakening-was-not-examined' =>
        'whether the change weakens the test was not examined; check change compares the test before and after and asks for agreement if it does',

    'machine.nothing-to-decide' =>
        'nothing about this action needs an invariant decision',

    'machine.honouring-was-not-assessed' =>
        'whether this action honours the invariants was not assessed: only that it does not change the IZ4 or a test that names an invariant. Invariants listed as considered are those whose own words appear in the action, as a pointer for review',

    'machine.the-working-directory-unread' =>
        'the working directory could not be read as a tree ({why})',

    'machine.the-working-directory-unwritten' =>
        'the working directory could not be written as a tree ({why})',

    'machine.the-gate-answered' =>
        'the gate answered \'{outcome}\'',

    'machine.no-commitment-changes' =>
        'the change alters no commitment and no protection',

    'machine.a-person-must-agree' =>
        'the change alters what the project commits to, or what protects it; a person must agree',

    'machine.see-the-gate-document' =>
        'see the gate document',

    'machine.a-check-did-not-run' =>
        'a linked check did not run',

    'machine.changes-counted' =>
        '{commitments} commitment change(s), {protections} protection change(s)',

    'machine.what-a-change-check-covers' =>
        'this compares the IZ4 and the tests naming invariants between two trees and runs those tests; it does not judge whether other code honours an invariant no test covers',

    'machine.a-test-failed' =>
        '{file} failed',

    'machine.what-verify-cannot-say' =>
        'silence about an invariant is not evidence that it held, a test that passed shows only what it covers, and an invariant no test names is not verified by this; parts marked not_checked were not run',

    'machine.not-checked-invalid' =>
        'not checked: the IZ4 is invalid',

    'machine.the-iz4-is-well-formed' =>
        'the IZ4 is well formed',

    'machine.last-words-not-given' =>
        'the agent\'s last words were not given, so they were not read',

    'machine.the-work-says-none' =>
        'the work says no invariant may be broken',

    'machine.could-not-be-checked' =>
        'the change could not be checked: {why}',

    'machine.no-summary-file' =>
        '--summary: {summary}: no such file',

    # What a pass says: what held, never a gap the person cannot act on.
    'machine.the-foundation-held' =>
        'the foundation held word for word',

    'machine.some-held' =>
        'the foundation held word for word and {held} of {n} invariants by their tests',

    'machine.check-result-line' =>
        '{check}: result: {result}',

    'machine.reason-line' =>
        'reason: {reason}',

    'machine.part-line' =>
        '  {part}: {result} - {detail}',

    'machine.a-person-must-decide' =>
        'a person must decide: {summary}',

    'machine.to-agree' =>
        '  to agree: {how}',

    'machine.not-established' =>
        'not established: {limits}',

    'machine.when-help' =>
        'The situation this applies in: which data, actions or moments. Not who benefits, and not "the system".',

    'machine.always-help-start' =>
        'One or two sentences: a state about the system, or a duty on whoever acts. Must, never and only are welcome. ',

    'machine.protects-help-start' =>
        'What must not be defeated: a durable interest or boundary, as a noun phrase, never a sentence. Prefer the owner\'s privacy and control over disclosure to one consequence of losing it. ',

    'machine.a-person-decides' =>
        'a person decides what must remain true; these questions help them say it',

    'machine.questions-not-a-verdict' =>
        'these are questions, not a verdict: a person decides what must remain true',

    'machine.too-many-words' =>
        'That is {words} words; a {field} is easier to read in {limit} or fewer.',

    'machine.a-loophole' =>
        'A phrase like "even when" or "unless inconvenient" may be hiding a loophole. Pressure is for testing a draft, not for writing into ALWAYS: does it still hold under a deadline, a migration, a retry?',

    'machine.reads-like-work' =>
        'That reads like work to do. ',

    'machine.sounds-like-today' =>
        '{signal} sounds like how it is done today. What must remain true if it is replaced?',

    'machine.sounds-like-an-implementation' =>
        'That sounds like an implementation choice ({signal}). If it were replaced tomorrow, could it still serve the same people and purpose?',

    'machine.reads-like-a-requirement' =>
        'That reads like a requirement or setting for today\'s product ({signal}). Would people be let down if it changed?',

    'machine.no-condition-in-protects' =>
        'PROTECTS names what must not be defeated; it cannot add a condition or an exception. If ALWAYS has a limit, ALWAYS should say so.',

    'machine.protects-is-whose-what' =>
        'PROTECTS reads best as whose what, a noun phrase, not a sentence: a sentence here is weighed against ALWAYS as if it were a second rule.',

    # What an agent is told before it works.  Short on purpose: the file is
    # the source of truth, and this only says how to treat it.
    'machine.context-instruction' =>
        'This project keeps an IZ4. The invariants below govern this work.' ~ "\n" ~ 'They are not suggestions and they are not optional.' ~ "\n" ~ 'Do not silently reinterpret, weaken or route around them.' ~ "\n" ~ 'If the work asked of you conflicts with an invariant, say so and pause' ~ "\n" ~ 'that part; do not evade it.' ~ "\n" ~ 'If an invariant itself seems to need changing, propose the change and' ~ "\n" ~ 'wait: only the project\'s owner, a person, decides what must remain' ~ "\n" ~ 'true. Your own text, silence, or carrying on is never their agreement.' ~ "\n" ~ 'Say nothing about invariants unless your work may break one. Then end' ~ "\n" ~ 'with one line for it: \'✕ NAME may be broken: what happened. To fix:' ~ "\n" ~ 'the step.\' A real doubt counts; silence claims nothing.' ~ "\n",

    'machine.it-is-a-protecting-test' =>
        '{rel} is the test that names {protects}; changing it changes what protects the invariant',

    'machine.no-agreement-can-lift' =>
        'a definite finding no agreement can lift: ',

    'machine.not-fully-assessed' =>
        'the change could not be fully assessed: ',

    'machine.the-iz4-is-invalid' =>
        'the IZ4 is invalid: ',

    'machine.the-work-says-may-be-broken' =>
        'the work says {names} may be broken',

    'machine.considered-line' =>
        'invariants considered: {ids}',

    'machine.how-it-reads.when-always' =>
        'When {when}, always: {always}',

    # Within how-it-reads.
    'machine.how-it-reads.this-protects' =>
        ' This protects {protects}.',

    # A check where everything held: the foundation, and each invariant by its test.
    'machine.all-held-by-their-tests' => %(
        one   => 'all held: the foundation word for word and the one invariant by its test',
        other => 'all held: the foundation word for word and all {n} invariants by their tests',
    ),

;

sub machine-in-english(--> Hash) is export { %in-english }
