# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words;

#| What iz4 says to a person, by dotted key:
#|
#|     phrase('core.no-such-file', file => 'IZ4')
#|     phrase('gate.tests-failed', n => 3)
#|     phrases('help.first-screen')
#|
#| The sentences are in catalogues under lib/IZ4/Words/, one for each part
#| of iz4 in each language; the code says which sentence, and with what in
#| it.  The language is the person's (IZ4_LANG, or what their terminal
#| says), falling back to English, which has every sentence.
#|
#| The words a program reads (a field of --json, a record of --brief, an
#| outcome word) are not here and are never translated: they stay beside
#| the code a caller depends on.  So do the foundation's texts and the
#| comments iz4 writes into an IZ4: they are part of the format.

use IZ4::Words::Dictionary;
use IZ4::Words::Locale;
use IZ4::Words::Catalogues;

# The dictionary this process speaks from, made when it first speaks.
my $spoken;

#| The dictionary iz4 speaks from here: the person's language, and the
#| catalogues iz4 carries.
sub the-dictionary() is export {
    $spoken //= IZ4::Words::Dictionary::Dictionary.new(locale => locale-of(%*ENV), catalogue => &catalogue-for);
}

#| Speak from another dictionary: a test's own, or one in a language the
#| test names.
sub speak-from($dictionary) is export { $spoken = $dictionary }

#| The sentence at a key, with its slots filled from what is named.
sub phrase(Str $key, *%with --> Str) is export { the-dictionary().phrase($key, %with) }

#| The lines at a key, each with its slots filled.
sub phrases(Str $key, *%with --> List) is export { the-dictionary().phrases($key, %with) }
