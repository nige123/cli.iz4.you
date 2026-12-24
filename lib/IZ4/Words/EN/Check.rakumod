# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Check;

# What iz4 says under the key 'check.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'check.file-facts-only' =>
        'checked: file facts only; a passing check never means the system is safe, harmless, or keeps its invariants',

    'check.for-what-is' =>
        'IS FOR WHAT: {what}',

    'check.for-who-is' =>
        'IS FOR WHO: {who}',

    'check.for-what-missing' =>
        'IS FOR WHAT: missing - what is this for? (\'iz4 add for-what ...\')',

    'check.for-who-missing' =>
        'IS FOR WHO: missing - who is this for? (\'iz4 add for-who ...\')',

    'check.add-for-what' =>
        'iz4 add for-what "what it is for"',

    'check.add-for-who' =>
        'iz4 add for-who "who it is for"',

    'check.some-unnamed' =>
        'invariants: {unnamed} of {count} unnamed - every invariant has a name',

    'check.none-of-its-own' =>
        'invariants: none of your own yet, which is a fine start (\'iz4 add\' helps you find one)',

    'check.every-one-named' =>
        'evidence: every invariant is named by a test ({named} of {count})',

    'check.write-the-assertion' =>
        'write the assertion for {id} in {file}',

    'check.review-the-draft' =>
        'review {file} ({id}): run it, make sure it can fail, then delete its first line',

    'check.not-yet-strict' =>
        'NOT YET {name}: {crosses} to remedy above (--strict) - do the next steps above, then \'iz4 check --strict\' again',

    'check.structure-has-errors' =>
        'structure: {errors} above - fix each line listed',

    'check.structure-is-valid.structure-valid' =>
        'structure: valid',

    # Within structure-is-valid.
    'check.structure-is-valid.above' =>
        ' ({warnings} above)',

    'check.all-named' =>
        'invariants: {count} of your own, named',

    'check.settling' =>
        'exploring: {count} settling, {named} with a test. Nothing waits on you; \'iz4 establish NAME\' when a promise is agreed.',

    'check.scaffold-only.evidence-only-a-scaffold' =>
        'evidence: {ids} {ids-b} only a scaffold - write the assertion in {files}',

    # Within scaffold-only.
    'check.scaffold-only.and-the-others' =>
        ' and the others',

    'check.draft-only.evidence-an-agent-drafted' =>
        'evidence: {ids} {ids-b} an agent-drafted test awaiting review - read {files}',

    # Within draft-only.
    'check.draft-only.and-the-others' =>
        ' and the others',

    # Within draft-only.
    'check.draft-only.run-it-make-sure' =>
        ', run it, make sure it can fail, then delete its first line',

    'check.no-test-names' =>
        'evidence: {ids} {ids-b} no test naming {it-or-them} - \'iz4 test\' scaffolds one',

    # What no checker can know, said every time.
    'check.what-no-checker-knows.the-system-keeps-its' =>
        'the system keeps its invariants (the foundation',

    # Within what-no-checker-knows.
    'check.what-no-checker-knows.and-its-own' =>
        ' and its own {count}',

    # Within what-no-checker-knows.
    'check.what-no-checker-knows.uncertain-a-checker-cannot' =>
        '): uncertain - a checker cannot verify natural-language invariants; review consequential changes against \'iz4 invariants\'',

    'check.checked-ok' =>
        ' ({crosses} to remedy above)',

    'check.not-yet' =>
        'NOT YET {name}: {errors} - do the next steps above, then \'iz4 check\' again',

;

sub check-in-english(--> Hash) is export { %in-english }
