# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 add' says, in its own words.  The sentences live here, apart
# from the logic that chooses them, so they can be read and rewritten as
# writing: lib/IZ4/Command/Add.rakumod adds the promise and decides which
# one is said.  A sentence with something in it is a sub named for the
# moment it is said; a sentence that never changes is a constant.
unit module IZ4::Command::Add::Words;

use IZ4::CLI::Talk;

# ------------------------------------------------------------ what can be added

constant ONE-PROMISE-AT-A-TIME is export = 'one promise, a question at a time';
constant WHAT-IS-THIS-FOR      is export = 'what is this for?';
constant WHO-IS-THIS-FOR       is export = 'who is this for?';

constant COACHED-ON-A-TERMINAL is export =
    "iz4 add coaches you on a terminal; in a script use:\n"
    ~ "  iz4 add promise 'what must remain true' --when='the situation it applies in' --protects='whose what it protects' --name=a-few-words [--established]";

sub needs-the-answer(Str $kind, Str $question --> Str) is export { "iz4 add $kind needs the answer: $question" }
sub set-heading(Str $heading --> Str)                  is export { "  ✓ Set $heading." }
sub unknown-kind(Str $kind --> Str)                    is export { "unknown kind '$kind'; IZ4 holds promise, for-what and for-who" }

# ------------------------------------------------------------ once it is added

constant NOTHING-ADDED        is export = '  · Nothing added.';
constant INTENTION-RECORDED   is export = '  Your intention is recorded. A test that names it is what checks it.';
constant A-TEST-THAT-NAMES-IT is export = 'a test that would fail if it stopped being true';

sub its-test(Str $short --> Str) is export { "iz4 test $short" }
sub then-establish(Str $short --> Str) is export { "then:  iz4 establish $short   (when its words are agreed)" }

sub added-while-coached(Str $id, Str $file --> Str) is export {
    "  ✓ Added PROMISE $id to $file, exploring: anyone may change its words while it settles.";
}

sub added(Str $id, Bool :$established --> Str) is export {
    "  ✓ Added PROMISE $id, {$established ?? 'established' !! 'exploring'}.";
}

sub how-it-is-held(Bool :$established --> Str) is export {
    $established ?? 'A change to its words waits for your yes, and a failing linked test holds the commit.'
                 !! 'Anyone may change its words while it settles, and a failing linked test warns.';
}

# ------------------------------------------------------------ not added, and why

constant SAY-WHEN-IT-APPLIES is export =
    "not added: say when it applies with --when='the situation', as WHEN is the first field of a promise";

sub say-whose-what(Str $nothing-protected --> Str) is export {
    "not added: say whose what it protects with --protects='a customer\'s money', as PROTECTS is the third field. $nothing-protected";
}

#| What the coach would say about a candidate of each kind.
sub not-an-invariant(Str $kind, $signal --> Str) is export {
    given $kind {
        when 'implementation' { "that sounds like an implementation choice ($signal), not an invariant. If it were replaced tomorrow, could it still serve the same people and purpose? If so, record it in an ADR or developer docs instead." }
        when 'mechanism'      { "$signal sounds like how it is done today. What must remain true if it is replaced? Add that instead." }
        when 'requirement'    { "that reads like a requirement or setting ($signal), not enduring intent. Pin it with a test, or say what would let people down if it changed." }
        when 'task'           { "that reads like work to do. Track it in your issues; IZ4 records what must stay true." }
        default               { Str }
    }
}

sub not-added(Str $why --> Str) is export {
    "not added: $why\n(--force adds it anyway, if you have judged that it must remain true)";
}

constant PROTECTS-RESTATES-ALWAYS is export =
    "not added: PROTECTS restates ALWAYS. What must not be defeated: which person, and what of theirs?\n(--force adds it anyway)";

# ------------------------------------------------------------ from elsewhere

constant THAT-IS-THIS-IZ4 is export = 'that is this IZ4: a promise is taken from another file or a pack';
constant HOLDS-NO-PROMISE is export = '  It holds no promise of its own.';
constant NONE-IS-ADDED    is export =
    'None is added until you name one. It arrives under your own domain, exploring, and its words are yours to change.';

sub holds-no-promise-named(Str $label, Str $which, @offered --> Str) is export {
    "$label holds no promise named $which. It holds: {@offered.map(*.<short>).join(', ') || 'none'}";
}

sub copied-in-from(Str $origin --> Str) is export {
    "Its words are those of $origin, copied in. From here they are yours: nothing ties this IZ4 to where they came from.";
}

sub no-iz4-at(Str $source --> Str) is export {
    "no IZ4 at $source: give the path to an IZ4, a directory that holds one, or a pack (saas, sovereignty)";
}

sub does-not-read(IO::Path $theirs --> Str) is export {
    "$theirs does not read as an IZ4, so nothing can be taken from it: iz4 check --file=$theirs says why";
}

sub the-iz4-at(IO::Path $theirs --> Str) is export { "the IZ4 at $theirs" }

sub promises-in(Int $count, Str $label --> Str) is export { "{counted($count, 'promise')} in $label" }

#| The starter packs, by the word a person types and the name they are read out by.
constant PACK-NAME is export = %(
    saas        => 'the SaaS Essentials pack',
    sovereignty => 'the Human Sovereignty pack',
);
