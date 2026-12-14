# Names: the domain a project's promises are named under, the name a
# person gives a new promise, and finding the promise a typed name means.
unit module IZ4::CLI::Naming;

use IZ4;
use IZ4::Document;
use IZ4::CLI::Talk;

#| The namespace a project's invariants are named under: from the file's
#| first line, or the option.  It is never asked for: every IZ4 says it.
sub choose-namespace(IO::Path $path, Str :$namespace --> Str) {
    my $ns = project-namespace($path, :given($namespace));
    user-error("the first line of {display-name($path)} names your domain: IZ4 your.domain") without $ns;
    with namespace-problem($ns) -> $why { user-error("'$ns' cannot be a namespace: $why") if $why }
    $ns;
}

#| The full identity for a new invariant: the name a person gave, under
#| the project's namespace.  A name that is already whole is taken as it
#| is.  On a terminal a missing name is asked for; a script must give it:
#| a name is a person's choice and is never made up here.
sub choose-identity(IO::Path $path, Str $name? is copy, Str :$namespace, Str :$text = '', Str :$for = 'it' --> List) is export {
    my $known = project-namespace($path, :given($namespace));
    without $name {
        user-error("an invariant needs a name: --name=a-few-words (lower case, joined by hyphens), which is how people and tools will refer to it")
            unless interactive();
        say "Name $for: a few lower-case words joined by hyphens, like owner-adjusted.";
        say "The name is how people, tests and tools refer to it, and it never changes.";
        for ^3 {
            my $answer = (ask("> ") // user-error('no name given')).trim;
            my $trial = is-identity($answer) ?? $answer !! $answer ~ '.' ~ ($known // 'example.com');
            if $answer ne '' && identity-problem($trial) eq '' { $name = $answer; last }
            say $answer eq '' ?? 'A name, like owner-adjusted.' !! "'$answer' cannot be used: {identity-problem($trial)}";
        }
        user-error('no name given') without $name;
    }
    $name = $name.trim;
    return ($name, $known) if is-identity($name) && (!$known || $name.ends-with(".$known"));
    if is-identity($name) && $known {
        note "note: $name is outside this project's namespace ($known); taken as the whole name";
        return ($name, Str);
    }
    my $ns = choose-namespace($path, :$namespace);
    (full-identity($name, $ns), $ns);
}

#| The heading a project's own invariant has in this file: PROMISE on a
#| card.
sub heading-of(IZ4::Document $doc --> Str) is export { 'PROMISE' }

#| The identity a person means, or what they typed when nothing matches:
#| the command that uses it says what is wrong.
sub which-invariant(IO::Path $path, Str $ref --> Str) is export {
    resolve-identity(check-doc($path), $ref) // $ref.trim;
}

#| One of the project's own promises, by its full name, its short name
#| (without the domain) or the start of either where that is unambiguous.
sub pick-invariant(IZ4::Document $doc, Str $which) is export {
    my @own = $doc.invariants.grep(*.id.defined);
    my $tail = '.' ~ ($doc.domain // '');
    my sub short($id) { $doc.domain && $id.ends-with($tail) ?? $id.substr(0, * - $tail.chars) !! $id }
    my @exact = @own.grep({ .id eq $which || short(.id) eq $which });
    return @exact[0] if @exact == 1;
    my @pre = @own.grep({ .id.starts-with($which) || short(.id).starts-with($which) });
    return @pre[0] if @pre == 1;
    user-error(@pre > 1 ?? "'$which' could be any of {@pre.map({ short(.id) }).join(', ')}: say more of the name" !! "no promise of this project is named '$which'");
}
