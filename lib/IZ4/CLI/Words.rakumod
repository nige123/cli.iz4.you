# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the parts every command shares say, in their own words: naming a
# promise, running a command, asking a person, finding the repository,
# showing progress.  The sentences live here, apart from the logic that
# chooses them.  This module uses nothing of iz4's own, so the shared
# parts can all use it.  A sentence with something in it is a sub named
# for the moment it is said; a sentence that never changes is a constant.
unit module IZ4::CLI::Words;

# ------------------------------------------------------------ naming a promise

sub names-your-domain($file --> Str) is export { "the first line of $file names your domain: IZ4 your.domain" }
sub cannot-be-a-namespace($ns, $why --> Str) is export { "'$ns' cannot be a namespace: $why" }

sub outside-the-namespace($name, $known --> Str) is export {
    "note: $name is outside this project's namespace ($known); taken as the whole name";
}

constant A-NAME-IS-NEEDED is export =
    'an invariant needs a name: --name=a-few-words (lower case, joined by hyphens), which is how people and tools will refer to it';

sub name-it($for --> List) is export {
    ("Name $for: a few lower-case words joined by hyphens, like owner-adjusted.",
     'The name is how people, tests and tools refer to it, and it never changes.');
}

constant NO-NAME-GIVEN is export = 'no name given';
constant A-NAME-LIKE   is export = 'A name, like owner-adjusted.';

sub that-name-cannot-be-used($answer, $why --> Str) is export { "'$answer' cannot be used: $why" }
sub no-promise-named($which --> Str)                is export { "no promise of this project is named '$which'" }

sub could-be-any-of($which, @names --> Str) is export {
    "'$which' could be any of {@names.join(', ')}: say more of the name";
}

# ------------------------------------------------------------ running a command

constant ENFORCEMENT-INACTIVE is export = 'The IZ4 intent is recorded, but harness enforcement is currently inactive.';

sub could-not-activate($version, $why --> Str) is export { "321 $version could not activate enforcement ($why)." }

sub no-harness-here($version --> Str) is export {
    "enforcement: 321 $version found no agent harness here, so there is nothing to wire.";
}

sub as-wired-and-read-back($version --> Str) is export { "enforcement, as 321 $version wired it and read it back:" }

sub driver-installed-for-enforcement($version, $path --> Str) is export {
    "321 $version installed at $path: the environment driver iz4 uses to activate enforcement.";
}

sub driver-updated-from($from, $version, $path --> Str) is export { "321 updated from $from to $version at $path." }

#| Why there is no driver, for each way getting one can go wrong.
sub why-no-driver($state, $note --> Str) is export {
    my $why = do given $state {
        when 'failed'  { "321 could not be installed ($note)" }
        when 'too-old' { "$note" }
        default        { "321 was left alone ($note)" }
    };
    "$why, so agent enforcement could not be activated.";
}

# ------------------------------------------------------------ asking a person

constant TWO-MACHINE-FORMS  is export = 'iz4: --json and --brief are two machine forms: choose one';
constant ONE-PLAIN-SENTENCE  is export = 'One plain sentence is plenty.';

sub no-answer($what --> Str) is export { "$what: no answer" }

# ------------------------------------------------------------ the repository

sub not-the-root-iz4($file, $root-name --> Str) is export {
    "the gate works on a repository root IZ4; $file is not named $root-name";
}

constant NOT-IN-GIT is export = 'not in a Git repository; the gate compares Git trees';

sub not-at-the-root($file, $root --> Str) is export { "$file is not at the repository root ($root)" }

# ------------------------------------------------------------ progress

sub checking-from-the-candidate($tests --> Str) is export { "checking $tests from the candidate tree ..." }

# ------------------------------------------------------------ for tools

constant ONE-JSON-ACTION is export =
    'check action reads one JSON object describing the action: operation, target, and optionally parameters, resource, repository, recipient, context';
