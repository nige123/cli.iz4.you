# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what `iz4 check` says, each finding as `what: detail`: which
# sentence is said, and what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Check.rakumod, each under a key that begins 'check.',
# so they can be read, rewritten and translated as writing.
unit module IZ4::Command::Check::Words;

use IZ4::CLI::Talk;
use IZ4::Words;

# ------------------------------------------------------------ the file itself

sub structure-has-errors(Int $errors --> Str) is export { phrase('check.structure-has-errors', errors => counted($errors, 'error')) }

sub structure-is-valid(Int $warnings --> Str) is export {
    phrase('check.structure-is-valid.structure-valid') ~ ($warnings ?? phrase('check.structure-is-valid.above', warnings => counted($warnings, 'warning')) !! '');
}

# ------------------------------------------------------------ the invariants

sub all-named(Int $count, $namespace --> Str) is export {
    phrase('check.all-named', count => $count) ~ ($namespace ?? " under $namespace" !! '');
}

# ------------------------------------------------------------ the evidence

sub settling(Int $count, Int $named --> Str) is export {
    phrase('check.settling', count => $count, named => $named);
}

sub has-or-have(@ids --> Str) { @ids == 1 ?? 'has' !! 'have' }

sub scaffold-only(@ids, %files --> Str) is export {
    phrase('check.scaffold-only.evidence-only-a-scaffold', ids => @ids.join(', '), ids-b => has-or-have(@ids), files => %files{@ids[0]}[0])
        ~ (@ids > 1 ?? phrase('check.scaffold-only.and-the-others') !! '');
}

sub draft-only(@ids, %files --> Str) is export {
    phrase('check.draft-only.evidence-an-agent-drafted', ids => @ids.join(', '), ids-b => has-or-have(@ids), files => %files{@ids[0]}[0])
        ~ (@ids > 1 ?? phrase('check.draft-only.and-the-others') !! '') ~ phrase('check.draft-only.run-it-make-sure');
}

sub no-test-names(@ids --> Str) is export {
    phrase('check.no-test-names', ids => @ids.join(', '), ids-b => has-or-have(@ids), it-or-them => @ids == 1 ?? 'it' !! 'them');
}

#| What no checker can know, said every time.
sub what-no-checker-knows(Int $count --> Str) is export {
    phrase('check.what-no-checker-knows.the-system-keeps-its') ~ ($count ?? phrase('check.what-no-checker-knows.and-its-own', count => $count) !! '') ~ phrase('check.what-no-checker-knows.uncertain-a-checker-cannot');
}

# ------------------------------------------------------------ the verdict

sub checked-ok(Str $name, Int $crosses --> Str) is export { "OK $name" ~ ($crosses ?? phrase('check.checked-ok', crosses => $crosses) !! '') }

sub not-yet(Str $name, Int $errors --> Str) is export {
    phrase('check.not-yet', name => $name, errors => counted($errors, 'error'));
}
