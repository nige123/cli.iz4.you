# Copyright Nige Ltd. Author: Nigel Hamilton.
# Base64, as a DSSE envelope carries its payload and signature: standard
# alphabet, padded.  Decoding only what the contract needs, strictly: a
# character outside the alphabet, or bad padding, is refused, because two
# spellings of one payload would be two payloads to a reader.
unit module IZ4::Evidence::Base64;

constant ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

#| The bytes a base64 string stands for, or Nil when it is not strict base64.
sub from-base64(Str $text --> Blob) is export {
    return Nil unless $text.chars %% 4;
    return Nil unless $text ~~ / ^ <[A..Z a..z 0..9 + /]>* '='**0..2 $ /;
    my %value = ALPHABET.comb.kv.map(-> $i, $c { $c => $i });
    my $padding = $text.ends-with('==') ?? 2 !! $text.ends-with('=') ?? 1 !! 0;
    my @bytes;
    for $text.comb(4) -> $quad {
        my $n = 0;
        $n = $n * 64 + (%value{$_} // 0) for $quad.comb;
        @bytes.append: ($n +> 16) +& 0xFF, ($n +> 8) +& 0xFF, $n +& 0xFF;
    }
    @bytes.pop for ^$padding;
    my $bytes = Blob.new(@bytes);
    # one spelling only: stray bits in the padding would make a second
    to-base64($bytes) eq $text ?? $bytes !! Nil;
}

#| The base64 of bytes, padded.
sub to-base64(Blob $bytes --> Str) is export {
    my @chars = ALPHABET.comb;
    my $out = '';
    for $bytes.list.rotor(3, :partial) -> @three {
        my $n = (@three[0] +< 16) + ((@three[1] // 0) +< 8) + (@three[2] // 0);
        my $quad = (18, 12, 6, 0).map({ @chars[($n +> $_) +& 63] }).join;
        $out ~= $quad.substr(0, @three.elems + 1) ~ ('=' x (3 - @three.elems));
    }
    $out;
}
