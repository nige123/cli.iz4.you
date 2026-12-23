# Copyright Nige Ltd. Author: Nigel Hamilton.
# What the parser says about an IZ4, in its own words: each problem it
# can find, with the step that clears it, and why a name cannot be used.
# The sentences live here, apart from the checks that choose them:
# lib/IZ4/Intent/Document.rakumod.
#
# A problem is a Pair: what is wrong => the fix, which is a command where
# iz4 has one and otherwise what to change by hand.  The format's own
# words (the values CHANGES REQUIRE and CHECKED WITH take, the foundation)
# are the parser's, so they come in as arguments.  This module uses
# nothing of iz4's own.
unit module IZ4::Intent::Words;

# ------------------------------------------------------------ the file as a whole

sub invisible-character(Int $ord --> Pair) is export {
    my $code = $ord.base(16).fmt('%4s').subst(' ', '0', :g);
    "invisible or direction-changing character U+$code in this line: what a person reads must be what is stored"
        => 'delete the character; retype the line if you cannot see where it is';
}

sub in-an-earlier-form($last --> Pair) is export {
    "this IZ4 is in an earlier form, which this iz4 no longer reads. iz4 $last is the last that moves it to promise cards: its 'iz4 migrate' shows what changes first. Nothing here was changed"
        => "run 'iz4 migrate' under iz4 $last, then come back to this version";
}

sub does-not-begin-as-an-iz4(Bool :$empty --> Pair) is export {
    return "expected 'IZ4' and your domain on the first line (file is empty)" => "start over: 'iz4 init' asks what and who this is for"
        if $empty;
    "expected 'IZ4' and your domain on the first line" => "put 'IZ4 your.domain' alone on the first line";
}

sub not-a-domain($domain, $why, $line --> Pair) is export {
    "'$domain' cannot be the project's domain: $why"
        => "write the domain your project answers for after IZ4 on line $line, like 'IZ4 honeywillow.com'";
}

sub unknown-block($words, $line, $elsewhere --> Pair) is export {
    "unknown block '$words': an IZ4 holds only IS FOR WHAT?, IS FOR WHO? and its promises - $elsewhere"
        => "move '$words' (line $line) out of the IZ4, or rewrite it as a promise if it must remain true";
}

sub a-stray-line($line --> Pair) is export {
    "this text belongs to a field (WHEN, ALWAYS, PROTECTS, CHANGES REQUIRE or CHECKED WITH) or is a stray line: a blank line ends a field"
        => "join the text on line $line to the field above it without a blank line, or delete it";
}

# ------------------------------------------------------------ the two questions

constant ADDS-THE-FOR-WHAT is export = 'iz4 add for-what "what it is for"';
constant ADDS-THE-FOR-WHO  is export = 'iz4 add for-who "who it is for"';

constant MISSING-FOR-WHAT is export = 'missing IS FOR WHAT?: what is this system for?' => ADDS-THE-FOR-WHAT;
constant MISSING-FOR-WHO  is export = 'missing IS FOR WHO?: who is this system for?' => ADDS-THE-FOR-WHO;

sub duplicate-question($kind, $line, $first --> Pair) is export {
    "duplicate $kind (first at line $first)" => "merge the $kind? on line $line into the one on line $first, then delete it";
}

sub empty-question($kind --> Pair) is export {
    "$kind is empty" => ($kind eq 'IS FOR WHAT' ?? ADDS-THE-FOR-WHAT !! ADDS-THE-FOR-WHO);
}

sub question-without-its-mark($kind, $line --> Pair) is export {
    "$kind is a question: write it as '$kind?'" => "add the ? after $kind on line $line";
}

# ------------------------------------------------------------ a card's fields

sub a-field-without-a-heading($label, $line, $domain --> Pair) is export {
    "$label has no PROMISE heading above it"
        => "put the promise's heading, like 'PROMISE charged-once.$domain', alone on a line above line $line";
}

sub duplicate-field($label, $name, $line, $first --> Pair) is export {
    "duplicate $label in $name (first at line $first)" => "merge the $label on line $line into the one on line $first, then delete it";
}

sub a-list-inside-a-list($what, $line --> Pair) is export {
    "a list inside a list, in $what: lists are flat, one item per dashed line"
        => "make the item on line $line a dashed line at the same indent as the others, or join it to the item above";
}

sub an-empty-item($what, $line --> Pair) is export {
    "an empty item in $what" => "write the item's words after the dash on line $line, or delete the line";
}

sub words-and-a-list($label, $name, $line --> Pair) is export {
    "$label of $name has words on its line and a list below it: one or the other"
        => "move the words on line $line into the list as its first item, or make the list one statement";
}

sub an-empty-field($label, $name, $line --> Pair) is export {
    "$label of $name is empty" => "write the words after $label on line $line, or a dashed list under it";
}

sub when-is-a-list($name, $line --> Pair) is export {
    "WHEN of $name is a list: WHEN is one statement, and the situations it covers are said in the sentence"
        => "write WHEN on line $line as one sentence, like 'a payment is attempted, whether for the first time or as a retry'";
}

sub changes-require-is-a-list($name, $line --> Pair) is export {
    "CHANGES REQUIRE of $name is a list: it takes exactly one value" => "keep one of the values on line $line and delete the rest";
}

sub fields-missing($name, @missing, $line --> Pair) is export {
    "$name has no {@missing.join(', ')}: every promise says when it applies (WHEN), what must remain true (ALWAYS), "
        ~ "whose what it protects (PROTECTS), what a change to it requires (CHANGES REQUIRE) and how it is checked (CHECKED WITH)"
        => "add {@missing.join(', ')} under $name on line $line";
}

sub fields-out-of-order($name, $line --> Pair) is export {
    "the fields of $name are out of order: they are written WHEN, ALWAYS, PROTECTS, then CHANGES REQUIRE and CHECKED WITH"
        => "reorder the fields of $name on line $line";
}

# ------------------------------------------------------------ the fixed values

sub an-unknown-change($name, $change, $free, $signed, $foundation --> Pair) is export {
    "CHANGES REQUIRE of $name is not one of the values it can take, as written: '$change'"
        => "write exactly one of: '$free', '$signed' (the foundation alone has '$foundation')";
}

sub an-unknown-check($name, $check, $warn, $block, $canon --> Pair) is export {
    "CHECKED WITH of $name is not one of the values it can take, as written: '$check'"
        => "write exactly '$warn' or '$block' (the foundation alone adds '$canon')";
}

sub checks-do-not-follow($name, $change, @checks, $line, Bool :$free --> Pair) is export {
    my $what-follows = @checks.map({ "'$_'" }).join(' and ');
    "CHECKED WITH of $name does not follow from its CHANGES REQUIRE: '$change' is checked with "
        ~ $what-follows ~ ($free ?? ' (a test cannot hold what the words are free to redefine)' !! '')
        => "write CHECKED WITH on line $line as $what-follows";
}

sub a-change-only-the-foundation-has($name, $foundation, $signed, $free, $line --> Pair) is export {
    "CHANGES REQUIRE of $name says '$foundation', which only the foundation carries" => "write '$signed' or '$free' on line $line";
}

sub a-check-only-the-foundation-has($name, $canon --> Pair) is export {
    "CHECKED WITH of $name says '$canon', which only the foundation carries"
        => "delete that line; a project promise is checked with its linked tests";
}

# ------------------------------------------------------------ names

sub not-the-whole-name($name, $kind, $domain, $line --> Pair) is export {
    "'$name' is not the whole name: a promise carries its full name, under this project's domain ($domain)"
        => "write the heading on line $line as '$kind $name.$domain'";
}

sub not-a-name($name, $problem, $domain, $line --> Pair) is export {
    "'$name' is not a name a promise can have: $problem (a promise carries its whole name, like charged-once.{$domain // 'example.com'})"
        => "rename the promise on line $line: lower-case words joined by hyphens, then your project's domain";
}

sub a-name-the-foundation-keeps($name, $namespace, @ids, $line --> Pair) is export {
    "$name: names directly under $namespace are the foundation's, and the foundation is the same in every IZ4 ({@ids.join(', ')})"
        => "rename the promise on line $line under your project's own domain";
}

sub a-duplicate-promise($name, $first, $line --> Pair) is export {
    "duplicate $name (first at line $first): a name is one promise" => "give the promise on line $line a name of its own";
}

sub a-withdrawn-name($name, $line --> Pair) is export {
    "$name reuses a withdrawn name: a name once given is never used for a different promise"
        => "give the promise on line $line a new name; if this is the withdrawn promise coming back unchanged, delete its 'was withdrawn' comment";
}

#| Why a name cannot be used, as identity-problem says it.
constant NAME-IS-EMPTY          is export = 'it is empty';
constant NAME-HAS-A-SPACE       is export = 'it has a space in it';
constant NAMES-ARE-LOWER-CASE   is export = 'names are lower case';
constant NAME-IS-TOO-LONG       is export = 'it is longer than 253 characters';
constant A-DOT-NEEDS-LABELS     is export = 'a dot must have a label on both sides';
constant A-LABEL-IS-TOO-LONG    is export = 'a label is at most 63 characters';
constant NAME-AND-DOMAIN        is export = 'it needs a name and a domain, like owner-adjusted.honeywillow.com';
constant ENDS-IN-A-DOMAIN       is export = 'it must end in a domain, and the last part of a domain has a letter in it';
constant A-NUMBER-IS-NOT-A-NAME is export = 'its first part is the invariant\'s own name, and a number is not a name: use a word or two';

sub a-character-names-cannot-use($char --> Str) is export { "'$char' cannot be used: a name is made of a-z, 0-9, hyphens and dots" }
sub a-label-with-a-hyphen-at-its-end($label --> Str) is export { "a label cannot begin or end with a hyphen ('$label')" }

# ------------------------------------------------------------ the foundation

constant RESTORE-THE-FOUNDATION is export = 'iz4 foundation restore';

sub the-foundation-is-missing(@missing --> Pair) is export {
    "the foundation is missing: every IZ4 carries {@missing.join(', ')} word for word "
        ~ "('iz4 foundation restore' writes {@missing == 1 ?? 'it' !! 'them'})" => RESTORE-THE-FOUNDATION;
}

sub not-a-foundation-name($name, @ids, $line --> Pair) is export {
    "FOUNDATION is the heading of the five foundation promises ({@ids.join(', ')}); $name is not one of them"
        => "write the heading on line $line as 'PROMISE $name', or restore the foundation with 'iz4 foundation restore'";
}

sub foundation-under-a-promise-heading($name --> Pair) is export {
    "$name is part of the foundation and is written under a FOUNDATION heading, not PROMISE ('iz4 foundation restore' puts it back)"
        => RESTORE-THE-FOUNDATION;
}

sub a-duplicate-foundation-card($name, $first --> Pair) is export {
    "duplicate $name (first at line $first)" => RESTORE-THE-FOUNDATION;
}

sub the-foundation-was-edited($name --> Pair) is export {
    "$name is part of the foundation and must read exactly as it does in every IZ4, its CHANGES REQUIRE and CHECKED WITH included; "
        ~ "it is not yours to edit ('iz4 foundation restore' puts it back)" => RESTORE-THE-FOUNDATION;
}

sub the-foundation-word-for-word($digest --> Str) is export { "the foundation: in the file word for word (sha256 $digest)" }

constant THE-FOUNDATION-IS-ALTERED is export = "the foundation is missing or altered - 'iz4 foundation restore' writes it back";
