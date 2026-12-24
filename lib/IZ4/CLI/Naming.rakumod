# Copyright Nige Ltd. Author: Nigel Hamilton.
# Names: the domain a project's promises are named under, the name a
# person gives a new promise, and finding the promise a typed name means.
unit module IZ4::CLI::Naming;

use IZ4;
use IZ4::Intent::Document;
use IZ4::CLI::Talk;
use IZ4::CLI::Words;
use IZ4::Words;

#| A promise's name as people say it: without the project's domain.
sub short-name(Str $id, Str $domain --> Str) is export {
    return $id if ($domain // '') eq '';
    return $id unless $id.ends-with(".$domain");
    $id.substr(0, * - $domain.chars - 1);
}

#| The namespace a project's invariants are named under: from the file's
#| first line, or the option.  It is never asked for: every IZ4 says it.
sub choose-namespace(IO::Path $path, Str :$namespace --> Str) {
    my $ns = project-namespace($path, :given($namespace));
    user-error(phrase('cli.names-your-domain', file => display-name($path))) without $ns;
    with namespace-problem($ns) -> $why { user-error(phrase('cli.cannot-be-a-namespace', ns => $ns, why => $why)) if $why }
    $ns;
}

#| Whether a name is already whole: a full name, under the project's
#| namespace where it has one.
sub is-whole-already(Str $name, $known --> Bool) {
    return False unless is-identity($name);
    return True unless $known;
    $name.ends-with(".$known");
}

#| The full identity for a new invariant: the name a person gave, under
#| the project's namespace.  A name that is already whole is taken as it
#| is.  On a terminal a missing name is asked for; a script must give it:
#| a name is a person's choice and is never made up here.
sub choose-identity(IO::Path $path, Str $name? is copy, Str :$namespace, Str :$text = '', Str :$for = 'it' --> List) is export {
    my $known = project-namespace($path, :given($namespace));
    $name //= ask-for-a-name($known, :$for);
    $name = $name.trim;
    return ($name, $known) if is-whole-already($name, $known);

    if is-identity($name) and $known {
        note phrase('cli.outside-the-namespace', name => $name, known => $known);
        return ($name, Str);
    }
    my $ns = choose-namespace($path, :$namespace);
    (full-identity($name, $ns), $ns);
}

#| Ask a person at a terminal for the name, up to three times.
sub ask-for-a-name(Str $known, Str :$for --> Str) {
    user-error(phrase('cli.a-name-is-needed')) unless interactive();
    .say for name-it($for);
    for ^3 {
        my $answer = (ask("> ") // user-error(phrase('cli.no-name-given'))).trim;
        my $trial  = is-identity($answer) ?? $answer !! $answer ~ '.' ~ ($known // 'example.com');
        return $answer if $answer ne '' and identity-problem($trial) eq '';
        say $answer eq '' ?? phrase('cli.a-name-like') !! phrase('cli.that-name-cannot-be-used', answer => $answer, why => identity-problem($trial));
    }
    user-error(phrase('cli.no-name-given'));
}

#| The identity a person means, or what they typed when nothing matches:
#| the command that uses it says what is wrong.
sub which-invariant(IO::Path $path, Str $ref --> Str) is export {
    resolve-identity(check-doc($path), $ref) // $ref.trim;
}

#| One of the project's own promises, by its full name, its short name
#| (without the domain) or the start of either where that is unambiguous.
sub pick-invariant(IZ4::Intent::Document $doc, Str $which) is export {
    my @own = $doc.invariants.grep(*.id.defined);
    my sub short($id) { short-name($id, $doc.domain) }

    my @exact = @own.grep({ .id eq $which || short(.id) eq $which });
    return @exact[0] if @exact == 1;
    my @starting = @own.grep({ .id.starts-with($which) || short(.id).starts-with($which) });
    return @starting[0] if @starting == 1;

    user-error(phrase('cli.no-promise-named', which => $which)) unless @starting;
    user-error(could-be-any-of($which, @starting.map({ short(.id) })));
}
