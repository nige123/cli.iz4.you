# Copyright Nige Ltd. Author: Nigel Hamilton.
# JSON for signed evidence, written and read exactly.  A signature covers
# bytes, so the writer makes the same bytes every time: keys in the order
# given, two spaces of indent, no final newline, as JavaScript's
# JSON.stringify(value, null, 2) writes them, so another program can make
# them too.  The reader is strict, because evidence comes from elsewhere:
# a duplicate key, trailing bytes or deep nesting is refused, never guessed.
unit module IZ4::Evidence::JSON;

use IZ4::Settings;

class X::IZ4::JSON is Exception is export {
    has Str $.why;
    has Int $.at;
    method message(--> Str) { "not strict JSON at byte {$!at}: {$!why}" }
}

# -------------------------------------------------------------- writing

#| An object whose keys keep their order: a list of pairs.  A Hash has no
#| order, so a statement is built from these.
class Ordered is export {
    has Pair @.pairs;
    method Hash(--> Hash) { %( @!pairs.map({ .key => plain(.value) }) ) }
}

#| An Ordered from pairs with quoted keys, ordered('name' => 'provider'):
#| a quoted key keeps the pair in order, where a bare one would become a
#| named argument and lose its place.
sub ordered(*@pairs --> Ordered) is export { Ordered.new(pairs => @pairs) }

#| The same value with every Ordered made a Hash, for code that reads it.
sub plain($v) is export {
    given $v {
        when Ordered    { $v.Hash }
        when Positional { $v.map({ plain($_) }).Array }
        default         { $v }
    }
}

#| The exact text of a value, as JSON.stringify(value, null, 2) writes it.
sub exact-json($v, Int $depth = 0 --> Str) is export {
    given $v {
        when !.defined  { 'null' }
        when Bool       { $v ?? 'true' !! 'false' }
        when Ordered    { object-text($v.pairs, $depth) }
        when Associative { object-text($v.pairs.sort(*.key).Array, $depth) }
        when Positional { array-text($v.list, $depth) }
        when Int        { $v.Str }
        when Numeric    { $v.Str }
        default         { quoted($v.Str) }
    }
}

#| The bytes a signature covers: the exact text in UTF-8, no final newline.
sub exact-bytes($v --> Blob) is export { exact-json($v).encode('utf8') }

sub indent(Int $depth --> Str) { '  ' x $depth }

sub object-text(@pairs, Int $depth --> Str) {
    return '{}' unless @pairs;
    my @lines = @pairs.map({ indent($depth + 1) ~ quoted(.key.Str) ~ ': ' ~ exact-json(.value, $depth + 1) });
    "\{\n" ~ @lines.join(",\n") ~ "\n" ~ indent($depth) ~ '}';
}

sub array-text(@items, Int $depth --> Str) {
    return '[]' unless @items;
    my @lines = @items.map({ indent($depth + 1) ~ exact-json($_, $depth + 1) });
    "[\n" ~ @lines.join(",\n") ~ "\n" ~ indent($depth) ~ ']';
}

#| A string as JSON.stringify quotes it: the quote, the backslash and
#| control characters escaped, everything else as it is.
sub quoted(Str $s --> Str) is export {
    my constant SHORT = %( "\b" => '\b', "\f" => '\f', "\n" => '\n', "\r" => '\r', "\t" => '\t' );
    my $out = $s.subst(/ <[\\"]> /, { '\\' ~ $_ }, :g);
    $out .= subst(/ <:Cc> /, { SHORT{.Str} // sprintf('\u%04x', .Str.ord) }, :g);
    '"' ~ $out ~ '"';
}

# -------------------------------------------------------------- reading

class StrictReader { ... }

#| Read JSON strictly from bytes: strict UTF-8, one value, nothing after it,
#| no duplicate key, no deeper than JSON-MOST-DEPTH.  Throws X::IZ4::JSON.
sub strict-json(Blob $bytes) is export {
    fail-at('larger than ' ~ JSON-MOST-BYTES ~ ' bytes', 0) if $bytes.bytes > JSON-MOST-BYTES;
    # on the bytes: a decoder may drop the mark before the text can show it
    fail-at('a byte-order mark', 0) if $bytes.bytes >= 3 && $bytes[0] == 0xEF && $bytes[1] == 0xBB && $bytes[2] == 0xBF;
    my $text = try $bytes.decode('utf8');
    fail-at('not UTF-8', 0) without $text;
    StrictReader.new(:$text).whole-document;
}

sub fail-at(Str $why, Int $at) { X::IZ4::JSON.new(:$why, :$at).throw }

#| One pass over the text.  Each method reads one kind of value where the
#| reading has got to, and leaves the reading just after it.
class StrictReader {
    has Str $.text is required;
    has Int $!at = 0;

    method whole-document() {
        my $value = self.value(0);
        self.skip-space;
        fail-at('text after the value', $!at) if $!at < $!text.chars;
        $value;
    }

    method skip-space() {
        $!at++ while $!at < $!text.chars && $!text.substr($!at, 1) eq any(' ', "\t", "\n", "\r");
    }

    method next-char(--> Str) { self.skip-space; $!at < $!text.chars ?? $!text.substr($!at, 1) !! '' }

    method value(Int $depth) {
        fail-at('nested deeper than ' ~ JSON-MOST-DEPTH, $!at) if $depth > JSON-MOST-DEPTH;
        given self.next-char {
            when '{' { self.object($depth) }
            when '[' { self.array($depth) }
            when '"' { self.string }
            when 't' { self.word('true', True) }
            when 'f' { self.word('false', False) }
            when 'n' { self.word('null', Any) }
            when ''  { fail-at('the text ends where a value should be', $!at) }
            default  { self.number }
        }
    }

    method object(Int $depth) {
        $!at++;
        my %seen;
        return %seen if self.closes('}');
        loop {
            fail-at('a key must be a string', $!at) unless self.next-char eq '"';
            my $key = self.string;
            fail-at("the key '$key' appears twice", $!at) if %seen{$key}:exists;
            self.expect(':');
            %seen{$key} = self.value($depth + 1);
            return %seen if self.closes('}');
            self.expect(',');
        }
    }

    method array(Int $depth) {
        $!at++;
        my @items;
        return @items if self.closes(']');
        loop {
            @items.push: self.value($depth + 1);
            return @items if self.closes(']');
            self.expect(',');
        }
    }

    method closes(Str $c --> Bool) {
        return False unless self.next-char eq $c;
        $!at++;
        True;
    }

    method expect(Str $c) {
        fail-at("'$c' expected", $!at) unless self.next-char eq $c;
        $!at++;
    }

    method word(Str $w, $value) {
        fail-at("'$w' expected", $!at) unless $!text.substr($!at, $w.chars) eq $w;
        $!at += $w.chars;
        $value;
    }

    method number() {
        my $m = $!text.substr($!at) ~~ / ^ '-'? [ '0' | <[1..9]> <[0..9]>* ] [ '.' <[0..9]>+ ]? [ <[eE]> <[+-]>? <[0..9]>+ ]? /;
        fail-at('not a JSON value', $!at) unless $m;
        $!at += $m.chars;
        $m.Str.contains(any('.', 'e', 'E')) ?? $m.Str.Num !! $m.Str.Int;
    }

    method string(--> Str) {
        $!at++;
        my $out = '';
        loop {
            fail-at('a string is not closed', $!at) if $!at >= $!text.chars;
            my $c = $!text.substr($!at++, 1);
            return $out if $c eq '"';
            fail-at('a control character inside a string', $!at - 1) if $c.ord < 0x20;
            $out ~= $c eq '\\' ?? self.escape !! $c;
        }
    }

    method escape(--> Str) {
        my constant SIMPLE = %( '"' => '"', '\\' => '\\', '/' => '/', 'b' => "\b", 'f' => "\f", 'n' => "\n", 'r' => "\r", 't' => "\t" );
        my $e = $!text.substr($!at++, 1);
        return SIMPLE{$e} if SIMPLE{$e}:exists;
        fail-at('an unknown escape', $!at - 1) unless $e eq 'u';
        my $hex = $!text.substr($!at, 4);
        fail-at('a \u escape needs four hex digits', $!at) unless $hex ~~ / ^ <xdigit> ** 4 $ /;
        $!at += 4;
        my $code = :16($hex);
        fail-at('a lone surrogate', $!at) if 0xD800 <= $code <= 0xDFFF;
        $code.chr;
    }
}
