# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 check' says, in its own words.  The sentences live here, apart
# from the logic that chooses them: lib/IZ4/Command/Check.rakumod looks at
# the file and decides which one is said.  Each finding is 'what: detail',
# and a program reads it that way (iz4 check --brief), so the part before
# the first colon is part of the contract.  A sentence with something in it
# is a sub named for the moment it is said; a sentence that never changes
# is a constant.
unit module IZ4::Command::Check::Words;

use IZ4::CLI::Talk;

constant FILE-FACTS-ONLY is export =
    'checked: file facts only; a passing check never means the system is safe, harmless, or keeps its invariants';

# ------------------------------------------------------------ the file itself

sub structure-has-errors(Int $errors --> Str) is export { "structure: {counted($errors, 'error')} above - fix each line listed" }

sub structure-is-valid(Int $warnings --> Str) is export {
    "structure: valid" ~ ($warnings ?? " ({counted($warnings, 'warning')} above)" !! '');
}

sub for-what-is(Str $what --> Str) is export { "IS FOR WHAT: $what" }
sub for-who-is(Str $who --> Str)   is export { "IS FOR WHO: $who" }

constant FOR-WHAT-MISSING is export = "IS FOR WHAT: missing - what is this for? ('iz4 add for-what ...')";
constant FOR-WHO-MISSING  is export = "IS FOR WHO: missing - who is this for? ('iz4 add for-who ...')";
constant ADD-FOR-WHAT     is export = 'iz4 add for-what "what it is for"';
constant ADD-FOR-WHO      is export = 'iz4 add for-who "who it is for"';

# ------------------------------------------------------------ the invariants

sub some-unnamed(Int $unnamed, Int $count --> Str) is export { "invariants: $unnamed of $count unnamed - every invariant has a name" }

constant NONE-OF-ITS-OWN is export = "invariants: none of your own yet, which is a fine start ('iz4 add' helps you find one)";

sub all-named(Int $count, $namespace --> Str) is export {
    "invariants: $count of your own, named" ~ ($namespace ?? " under $namespace" !! '');
}

# ------------------------------------------------------------ the evidence

sub every-one-named(Int $named, Int $count --> Str) is export { "evidence: every invariant is named by a test ($named of $count)" }

sub settling(Int $count, Int $named --> Str) is export {
    "exploring: $count settling, $named with a test. Nothing waits on you; 'iz4 establish NAME' when a promise is agreed.";
}

sub has-or-have(@ids --> Str) { @ids == 1 ?? 'has' !! 'have' }

sub scaffold-only(@ids, %files --> Str) is export {
    "evidence: {@ids.join(', ')} {has-or-have(@ids)} only a scaffold - write the assertion in {%files{@ids[0]}[0]}"
        ~ (@ids > 1 ?? ' and the others' !! '');
}

sub write-the-assertion(Str $id, Str $file --> Str) is export { "write the assertion for $id in $file" }

sub draft-only(@ids, %files --> Str) is export {
    "evidence: {@ids.join(', ')} {has-or-have(@ids)} an agent-drafted test awaiting review - read {%files{@ids[0]}[0]}"
        ~ (@ids > 1 ?? ' and the others' !! '') ~ ", run it, make sure it can fail, then delete its first line";
}

sub review-the-draft(Str $id, Str $file --> Str) is export {
    "review $file ($id): run it, make sure it can fail, then delete its first line";
}

sub no-test-names(@ids --> Str) is export {
    "evidence: {@ids.join(', ')} {has-or-have(@ids)} no test naming {@ids == 1 ?? 'it' !! 'them'} - 'iz4 test' scaffolds one";
}

#| What no checker can know, said every time.
sub what-no-checker-knows(Int $count --> Str) is export {
    "the system keeps its invariants (the foundation" ~ ($count ?? " and its own $count" !! '') ~ "): uncertain - a checker cannot verify "
        ~ "natural-language invariants; review consequential changes against 'iz4 invariants'";
}

# ------------------------------------------------------------ the verdict

sub checked-ok(Str $name, Int $crosses --> Str) is export { "OK $name" ~ ($crosses ?? " ($crosses to remedy above)" !! '') }

sub not-yet-strict(Str $name, Int $crosses --> Str) is export {
    "NOT YET $name: $crosses to remedy above (--strict) - do the next steps above, then 'iz4 check --strict' again";
}

sub not-yet(Str $name, Int $errors --> Str) is export {
    "NOT YET $name: {counted($errors, 'error')} - do the next steps above, then 'iz4 check' again";
}
