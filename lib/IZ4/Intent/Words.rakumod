# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing what the parser says: each problem it finds in an IZ4 with the
# step that clears it, and why a name cannot be used: which sentence is
# said, and what goes in it.  The sentences themselves are in
# lib/IZ4/Words/EN/Intent.rakumod, each under a key that begins 'intent.',
# so they can be read, rewritten and translated as writing.
#
# A problem is a Pair: what is wrong => the fix, which is a command where
# iz4 has one and otherwise what to change by hand.  The format's own
# words (the values CHANGES REQUIRE and CHECKED WITH take, the foundation)
# are the parser's, so they come in as arguments.  This module uses
# nothing of iz4's own but the dictionary.
unit module IZ4::Intent::Words;

use IZ4::Words;

# ------------------------------------------------------------ the file as a whole

sub invisible-character(Int $ord --> Pair) is export {
    my $code = $ord.base(16).fmt('%4s').subst(' ', '0', :g);
    "invisible or direction-changing character U+$code in this line: what a person reads must be what is stored"
        => phrase('intent.invisible-character');
}

sub in-an-earlier-form($last --> Pair) is export {
    "this IZ4 is in an earlier form, which this iz4 no longer reads. iz4 $last is the last that moves it to promise cards: its 'iz4 migrate' shows what changes first. Nothing here was changed"
        => phrase('intent.in-an-earlier-form', last => $last);
}

sub does-not-begin-as-an-iz4(Bool :$empty --> Pair) is export {
    return "expected 'IZ4' and your domain on the first line (file is empty)" => phrase('intent.does-not-begin-as-an-iz4.start-over-iz-init')
        if $empty;
    "expected 'IZ4' and your domain on the first line" => phrase('intent.does-not-begin-as-an-iz4.put-iz-your-domain');
}

sub not-a-domain($domain, $why, $line --> Pair) is export {
    "'$domain' cannot be the project's domain: $why"
        => phrase('intent.not-a-domain', line => $line);
}

sub unknown-block($words, $line, $elsewhere --> Pair) is export {
    "unknown block '$words': an IZ4 holds only IS FOR WHAT?, IS FOR WHO? and its promises - $elsewhere"
        => phrase('intent.unknown-block', words => $words, line => $line);
}

sub a-stray-line($line --> Pair) is export {
    "this text belongs to a field (WHEN, ALWAYS, PROTECTS, CHANGES REQUIRE or CHECKED WITH) or is a stray line: a blank line ends a field"
        => phrase('intent.a-stray-line', line => $line);
}

# ------------------------------------------------------------ the two questions

sub adds-the-for-what() is export { phrase('intent.adds-the-for-what') }
sub adds-the-for-who() is export { phrase('intent.adds-the-for-who') }

sub missing-for-what(--> Pair) is export { phrase('intent.missing-for-what') => adds-the-for-what() }
sub missing-for-who(--> Pair) is export  { phrase('intent.missing-for-who') => adds-the-for-who() }

sub duplicate-question($kind, $line, $first --> Pair) is export {
    "duplicate $kind (first at line $first)" => phrase('intent.duplicate-question', kind => $kind, line => $line, first => $first);
}

sub empty-question($kind --> Pair) is export {
    phrase('intent.empty-question', :$kind) => ($kind eq 'IS FOR WHAT' ?? adds-the-for-what() !! adds-the-for-who());
}

sub question-without-its-mark($kind, $line --> Pair) is export {
    "$kind is a question: write it as '$kind?'" => phrase('intent.question-without-its-mark', kind => $kind, line => $line);
}

# ------------------------------------------------------------ a card's fields

sub a-field-without-a-heading($label, $line, $domain --> Pair) is export {
    "$label has no PROMISE heading above it"
        => phrase('intent.a-field-without-a-heading', domain => $domain, line => $line);
}

sub duplicate-field($label, $name, $line, $first --> Pair) is export {
    "duplicate $label in $name (first at line $first)" => phrase('intent.duplicate-field', label => $label, line => $line, first => $first);
}

sub a-list-inside-a-list($what, $line --> Pair) is export {
    "a list inside a list, in $what: lists are flat, one item per dashed line"
        => phrase('intent.a-list-inside-a-list', line => $line);
}

sub an-empty-item($what, $line --> Pair) is export {
    "an empty item in $what" => phrase('intent.an-empty-item', line => $line);
}

sub words-and-a-list($label, $name, $line --> Pair) is export {
    "$label of $name has words on its line and a list below it: one or the other"
        => phrase('intent.words-and-a-list', line => $line);
}

sub an-empty-field($label, $name, $line --> Pair) is export {
    "$label of $name is empty" => phrase('intent.an-empty-field', label => $label, line => $line);
}

sub when-is-a-list($name, $line --> Pair) is export {
    "WHEN of $name is a list: WHEN is one statement, and the situations it covers are said in the sentence"
        => phrase('intent.when-is-a-list', line => $line);
}

sub changes-require-is-a-list($name, $line --> Pair) is export {
    "CHANGES REQUIRE of $name is a list: it takes exactly one value" => phrase('intent.changes-require-is-a-list', line => $line);
}

sub fields-missing($name, @missing, $line --> Pair) is export {
    phrase('intent.fields-missing.has-no-every-promise', name => $name, missing => @missing.join(', '))
        ~ "whose what it protects (PROTECTS), what a change to it requires (CHANGES REQUIRE) and how it is checked (CHECKED WITH)"
        => phrase('intent.fields-missing.add-under-on-line', missing => @missing.join(', '), name => $name, line => $line);
}

sub fields-out-of-order($name, $line --> Pair) is export {
    "the fields of $name are out of order: they are written WHEN, ALWAYS, PROTECTS, then CHANGES REQUIRE and CHECKED WITH"
        => phrase('intent.fields-out-of-order', name => $name, line => $line);
}

# ------------------------------------------------------------ the fixed values

sub an-unknown-change($name, $change, $free, $signed, $foundation --> Pair) is export {
    "CHANGES REQUIRE of $name is not one of the values it can take, as written: '$change'"
        => phrase('intent.an-unknown-change', free => $free, signed => $signed, foundation => $foundation);
}

sub an-unknown-check($name, $check, $warn, $block, $canon --> Pair) is export {
    "CHECKED WITH of $name is not one of the values it can take, as written: '$check'"
        => phrase('intent.an-unknown-check', warn => $warn, block => $block, canon => $canon);
}

sub checks-do-not-follow($name, $change, @checks, $line, Bool :$free --> Pair) is export {
    my $what-follows = @checks.map({ "'$_'" }).join(' and ');
    phrase('intent.checks-do-not-follow.checked-with-of-does', name => $name, change => $change)
        ~ $what-follows ~ ($free ?? phrase('intent.checks-do-not-follow.a-test-cannot-hold') !! '')
        => phrase('intent.checks-do-not-follow.write-checked-with-on', line => $line, what-follows => $what-follows);
}

sub a-change-only-the-foundation-has($name, $foundation, $signed, $free, $line --> Pair) is export {
    "CHANGES REQUIRE of $name says '$foundation', which only the foundation carries" => phrase('intent.a-change-only-the-foundation-has', signed => $signed, free => $free, line => $line);
}

sub a-check-only-the-foundation-has($name, $canon --> Pair) is export {
    "CHECKED WITH of $name says '$canon', which only the foundation carries"
        => phrase('intent.a-check-only-the-foundation-has');
}

# ------------------------------------------------------------ names

sub not-the-whole-name($name, $kind, $domain, $line --> Pair) is export {
    "'$name' is not the whole name: a promise carries its full name, under this project's domain ($domain)"
        => phrase('intent.not-the-whole-name', line => $line, kind => $kind, name => $name, domain => $domain);
}

sub not-a-name($name, $problem, $domain, $line --> Pair) is export {
    "'$name' is not a name a promise can have: $problem (a promise carries its whole name, like charged-once.{$domain // 'example.com'})"
        => phrase('intent.not-a-name', line => $line);
}

sub a-name-the-foundation-keeps($name, $namespace, @ids, $line --> Pair) is export {
    "$name: names directly under $namespace are the foundation's, and the foundation is the same in every IZ4 ({@ids.join(', ')})"
        => phrase('intent.a-name-the-foundation-keeps', line => $line);
}

sub a-duplicate-promise($name, $first, $line --> Pair) is export {
    "duplicate $name (first at line $first): a name is one promise" => phrase('intent.a-duplicate-promise', line => $line);
}

sub a-withdrawn-name($name, $line --> Pair) is export {
    "$name reuses a withdrawn name: a name once given is never used for a different promise"
        => phrase('intent.a-withdrawn-name', line => $line);
}

# ------------------------------------------------------------ the foundation

sub the-foundation-is-missing(@missing --> Pair) is export {
    phrase('intent.the-foundation-is-missing', missing => @missing.join(', '))
        ~ "('iz4 foundation restore' writes {@missing == 1 ?? 'it' !! 'them'})" => phrase('intent.restore-the-foundation');
}

sub not-a-foundation-name($name, @ids, $line --> Pair) is export {
    "FOUNDATION is the heading of the five foundation promises ({@ids.join(', ')}); $name is not one of them"
        => phrase('intent.not-a-foundation-name', line => $line, name => $name);
}

sub foundation-under-a-promise-heading($name --> Pair) is export {
    phrase('intent.foundation-under-a-promise-heading', :$name) => phrase('intent.restore-the-foundation');
}

sub a-duplicate-foundation-card($name, $first --> Pair) is export {
    phrase('intent.a-duplicate-foundation-card', :$name, :$first) => phrase('intent.restore-the-foundation');
}

sub the-foundation-was-edited($name --> Pair) is export {
    phrase('intent.the-foundation-was-edited', name => $name)
        ~ "it is not yours to edit ('iz4 foundation restore' puts it back)" => phrase('intent.restore-the-foundation');
}
