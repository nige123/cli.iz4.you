# Copyright Nige Ltd. Author: Nigel Hamilton.
# The Git repository round an IZ4: its root, the id of the tree as it is
# now, and the record of the last run of the protecting tests, which is
# kept in the Git directory, outside every tree.
unit module IZ4::CLI::Repository;

use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::CLI::Talk;
use IZ4::CLI::Words;
use IZ4::Words;

# ------------------------------------------------------------ the root

#| The repository root the gate works on: where the IZ4 named by $file is,
#| which has to be the root of a Git repository.
sub gate-root(Str $file --> IO::Path) is export {
    my $path = try resolve-target($file);
    # no IZ4 here: if this is a repository whose HEAD has one, the gate's answer is that it is gone
    return repository-that-had-an-iz4() // $!.rethrow without $path;

    user-error(phrase('cli.not-the-root-iz4', file => display-name($path), root-name => ROOT-NAME)) unless $path.basename eq ROOT-NAME;
    my ($rc, $out, $) = git($path, 'rev-parse', '--show-toplevel');
    user-error(phrase('cli.not-in-git')) if $rc != 0;
    my $root = $out.trim.IO;
    user-error(phrase('cli.not-at-the-root', file => display-name($path), root => $root)) unless $path.parent.resolve eq $root.resolve;
    $root;
}

sub repository-that-had-an-iz4(--> IO::Path) {
    my ($rc, $out, $) = git($*CWD.add(ROOT-NAME), 'rev-parse', '--show-toplevel');
    return IO::Path unless $rc == 0;
    my $root = $out.trim.IO;
    git($root.add(ROOT-NAME), 'cat-file', '-e', 'HEAD:' ~ ROOT-NAME)[0] == 0 ?? $root !! IO::Path;
}

#| The command that runs one linked test: the one given (a flag, or
#| IZ4_CHECK_CMD), else this repository's own 'git config iz4.checkCmd'.
#| That lives in .git/config, outside every tree, so a candidate cannot
#| set it.  None means the default for the repository's test language.
sub check-command-for(IO::Path $iz4, Str $given --> Str) is export {
    return $given with $given;
    my ($rc, $out, $) = git($iz4, 'config', '--get', 'iz4.checkCmd');
    $rc == 0 && $out.trim ne '' ?? $out.trim !! Str;
}

# ------------------------------------------------------------ the tree

#| What the working tree is, as one id: HEAD's tree, plus every path Git
#| sees as changed or untracked with the content it has now.  Two trees
#| with the same id have the same files, so a test run on one speaks for
#| the other.
sub tree-id(IO::Path $root --> Str) is export {
    my $iz4 = $root.add(ROOT-NAME);
    my ($rc, $head, $) = git($iz4, 'rev-parse', 'HEAD^{tree}');
    return '' if $rc != 0 and git($iz4, 'rev-parse', '--git-dir')[0] != 0;

    my ($, $status, $) = git($iz4, 'status', '--porcelain', '--untracked-files=all');
    my @touched = $status.lines.map({ .substr(3).subst(/^ .* ' -> ' /, '') });
    my @present = @touched.grep({ $root.add($_).f }).sort;
    my @gone    = @touched.grep({ !$root.add($_).f }).sort;
    my @ids     = content-ids($root, @present);

    my @parts = ($rc == 0 ?? $head.trim !! 'no-head'),
                |@present.keys.map({ "{@present[$_]}={@ids[$_] // ''}" }),
                |@gone.map({ "$_=gone" });
    my $whole = @parts.join("\n");
    git-fed($root, $whole, 'hash-object', '--stdin').trim || $whole;
}

#| The content id of each path as it is now, in one git call.
sub content-ids(IO::Path $root, @paths --> List) {
    return () unless @paths;
    git-fed($root, @paths.join("\n") ~ "\n", 'hash-object', '--stdin-paths').lines.List;
}

#| Run git with something to read on its standard input; what it wrote.
sub git-fed(IO::Path $root, Str $input, *@args --> Str) {
    my $git = run 'git', '-C', $root.Str, |@args, :in, :out, :err;
    $git.in.print($input);
    $git.in.close;
    my $out = $git.out.slurp(:close);
    $git.err.slurp(:close);
    $out;
}

# ------------------------------------------------------------ the last run

#| Where the last run of the protecting tests is kept: beside the
#| repository's own data, outside every tree, so a candidate cannot write it.
sub checks-record(IO::Path $root --> IO::Path) is export {
    my ($rc, $out, $) = git($root.add(ROOT-NAME), 'rev-parse', '--git-dir');
    return IO::Path if $rc != 0;
    my $git-dir = $out.trim.IO;
    $git-dir = $root.add($git-dir) unless $git-dir.is-absolute;
    $git-dir.add('iz4').add('checks.json');
}

#| Remember what 'iz4 status' just ran: the outcome of each test that names
#| an invariant, and the id of the tree it ran against.
sub record-checks(IO::Path $root, @checks, Str :$tree = tree-id($root), :%enforcement, Str :$launcher, Str :$cmd = '') is export {
    my $record = checks-record($root) // return;
    $record.parent.mkdir;
    $record.spurt(json-encode(%(
        schema      => 'iz4-checks/2',
        at          => DateTime.now.utc.Str,
        tree        => $tree,
        checks      => @checks.List,
        enforcement => %enforcement,
        launcher    => ($launcher // ''),
        cmd         => $cmd )));
}

#| The last run, if it still speaks for this tree: the tree is the same,
#| file for file.  Returns the record (checks and when), else nothing.
sub last-run(IO::Path $root, Str :$tree = tree-id($root) --> Hash) is export {
    my $record = checks-record($root);
    return %() unless $record.defined;
    return %() unless $record.f;
    my %run = (try Rakudo::Internals::JSON.from-json($record.slurp)) // return %();
    return %() unless (%run<tree> // '') eq $tree;
    return %() if $tree eq '';
    %run;
}

sub recorded-checks(IO::Path $root --> List) is export { (last-run($root)<checks> // ()).list }
