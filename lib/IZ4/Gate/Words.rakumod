# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what the gate's document says: each change it finds, how each
# test went, where an approval stands, the next steps: which sentence is
# said, and what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Gate.rakumod, each under a key that begins 'gate.', so
# they can be read, rewritten and translated as writing.  A program reads
# these words byte for byte, so they are always said in English
# (WORDS-PROGRAMS-READ).
#
# Anything the gate knows (the foundation's names, a digest, a limit)
# comes in as an argument, so this module uses nothing of iz4's own but
# the dictionary.
unit module IZ4::Gate::Words;

use IZ4::Words;

# ------------------------------------------------------------ the trees

#| The unstaged paths, as a person reads them: some named, the rest counted.
sub not-staged(@named, $more, $all --> Str) is export {
    my $names = $more ?? @named.join(', ') ~ phrase('gate.not-staged.and-more', more => $more)
             !! @named == 1 ?? @named[0]
             !! @named[0 ..^ *-1].join(', ') ~ " and {@named.tail}";
    $names ~ ($all == 1 ?? ' has' !! ' have') ~ phrase('gate.not-staged.changes-that-are-not');
}

# ------------------------------------------------------------ what changed in the IZ4

sub as-foundation-cards(@ids, $digest --> Str) is export { phrase('gate.as-foundation-cards', ids => @ids.join(', '), digest => $digest) }

# ------------------------------------------------------------ how a test went

sub no-runner-for($language --> Str) is export {
    phrase('gate.no-runner-for', :$language, file => '{file}');   # the example shows the {file} a runner is given
}

sub a-dependency-is-missing($missing --> Str) is export {
    phrase('gate.could-not-run-it') ~ phrase('gate.a-dependency-is-missing', missing => $missing);
}

sub failing-while-exploring(@files --> Str) is export {
    phrase('gate.failing-while-exploring', n => +@files, ending => +@files == 1 ?? '' !! 's', files => @files.join(', '), the-promise-or-the-promises => @files == 1 ?? 'the promise is' !! 'the promises are');
}

sub checks-not-run($skipped --> Str) is export {
    phrase('gate.checks-not-run', skipped => $skipped, has-or-s-have => $skipped == 1 ?? ' has' !! 's have', it-or-them => $skipped == 1 ?? 'it' !! 'them');
}

# ------------------------------------------------------------ the proposal, as a person reads it

sub promise-shown($id --> Str) is export { !$id.defined ?? phrase('gate.promise-shown') !! "PROMISE $id" }

# ------------------------------------------------------------ the next steps

sub make-the-test-pass($file, @invariants --> Str) is export {
    phrase('gate.make-the-test-pass', file => $file, invariants => @invariants.join(', '));
}

# ------------------------------------------------------------ the shared hook

sub the-shared-hook-only-holds($shared --> Str) is export {
    phrase('gate.the-shared-hook-only-holds', shared => $shared);
}

# ------------------------------------------------------------ a review

sub the-projects-promises($own --> Str) is export { $own == 1 ?? phrase('gate.the-projects-promises.the-project-s-one') !! phrase('gate.the-projects-promises.the-project-s-promises', own => $own) }

sub reviewed($what, $files, $against --> Str) is export {
    phrase('gate.reviewed.reviewed-file', what => $what, files => $files) ~ ($files == 1 ?? '' !! 's') ~ phrase('gate.reviewed.changed-against-the-foundation', against => $against);
}

sub this-change-touches(@labels --> Str) is export {
    phrase('gate.this-change-touches', labels => @labels.join(', '));
}

sub hooks-run-from-elsewhere($path, $hook, $manual --> Str) is export {
    phrase('gate.hooks-run-from-elsewhere', path => $path, hook => $hook, manual => $manual);
}

# ------------------------------------------------------------ drafting a test

sub there-is-no-scaffold-for($lang, @languages --> Str) is export { phrase('gate.there-is-no-scaffold-for', lang => $lang, languages => @languages.join(', ')) }

#| The opening of what an agent is asked when it drafts a test: what a
#| promise is, and the rules a test must keep.
sub ask-for-a-test() is export { phrase('gate.ask-for-a-test') }

#| The rest of the rules: how the test names its promise, and how to refuse.
sub how-the-test-is-found($heading, $label --> Str) is export {
    qq:to/END/;
    - Begin the file with a comment line "$heading <its full name>",
      exactly as the name is given below, then comments quoting its words
      and "$label <what it protects>", in the comment style of the language.
      The name is how the test is found: write it whole, never shortened.
    - If the promise cannot be tested from what you can see - it depends on
      product intent, an external system, or code that is not here - reply
      with exactly one line: CANNOT: <one sentence saying why and what would
      be needed>.
    - Reply with the file content only: no fences, no commentary before or
      after.

    END
}
