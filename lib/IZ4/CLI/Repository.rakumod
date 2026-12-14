# The Git repository round an IZ4: its root, the id of the tree as it is
# now, and the record of the last run of the protecting tests, which is
# kept in the Git directory, outside every tree.
unit module IZ4::CLI::Repository;

use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::CLI::Talk;

sub gate-root(Str $file --> IO::Path) is export {
    my $path = try resolve-target($file);
    without $path {
        # no IZ4 here: if this is a repository whose HEAD has one, the gate's answer is that it is gone
        my ($rc, $out, $) = git($*CWD.add(ROOT-NAME), 'rev-parse', '--show-toplevel');
        my $root = $rc == 0 ?? $out.trim.IO !! IO::Path;
        return $root if $root.defined && git($root.add(ROOT-NAME), 'cat-file', '-e', 'HEAD:' ~ ROOT-NAME)[0] == 0;
        $!.rethrow;
    }
    user-error("the gate works on a repository root IZ4; {display-name($path)} is not named {ROOT-NAME}") unless $path.basename eq ROOT-NAME;
    my ($rc, $out, $) = git($path, 'rev-parse', '--show-toplevel');
    user-error('not in a Git repository; the gate compares Git trees') if $rc != 0;
    my $root = $out.trim.IO;
    user-error("{display-name($path)} is not at the repository root ({$root})") unless $path.parent.resolve eq $root.resolve;
    $root;
}

#| Where the last run of the protecting tests is kept: beside the
#| repository's own data, outside every tree, so a candidate cannot write it.
sub checks-record(IO::Path $root --> IO::Path) is export {
    my ($rc, $out, $) = git($root.add(ROOT-NAME), 'rev-parse', '--git-dir');
    return IO::Path if $rc != 0;
    my $dir = $out.trim.IO; $dir = $root.add($dir) unless $dir.is-absolute;
    $dir.add('iz4').add('checks.json');
}

#| What the working tree is, as one id: HEAD's tree, plus every path Git
#| sees as changed or untracked with the content it has now.  Two trees
#| with the same id have the same files, so a test run on one speaks for
#| the other.
sub tree-id(IO::Path $root --> Str) is export {
    my ($rc, $head, $) = git($root.add(ROOT-NAME), 'rev-parse', 'HEAD^{tree}');
    return '' if $rc != 0 && git($root.add(ROOT-NAME), 'rev-parse', '--git-dir')[0] != 0;
    my ($, $st, $) = git($root.add(ROOT-NAME), 'status', '--porcelain', '--untracked-files=all');
    my @parts = ($rc == 0 ?? $head.trim !! 'no-head');
    # every changed or untracked path with its content id, in one git call
    my @paths = $st.lines.map({ .substr(3).subst(/^ .* ' -> ' /, '') }).grep({ $root.add($_).f }).sort;
    if @paths {
        my $h = run 'git', '-C', $root.Str, 'hash-object', '--stdin-paths', :in, :out, :err;
        $h.in.print(@paths.join("\n") ~ "\n"); $h.in.close;
        my @ids = $h.out.slurp(:close).lines; $h.err.slurp(:close);
        @parts.push: "{@paths[$_]}={@ids[$_] // ''}" for ^@paths;
    }
    @parts.push: "$_=gone" for $st.lines.map({ .substr(3).subst(/^ .* ' -> ' /, '') }).grep({ !$root.add($_).f }).sort;
    my $p = run 'git', '-C', $root.Str, 'hash-object', '--stdin', :in, :out, :err;
    $p.in.print(@parts.join("\n")); $p.in.close;
    my $id = $p.out.slurp(:close).trim; $p.err.slurp(:close);
    $id || @parts.join("\n");
}

#| Remember what 'iz4 status' just ran: the outcome of each test that names
#| an invariant, and the id of the tree it ran against.
sub record-checks(IO::Path $root, @checks, Str :$tree = tree-id($root), :%enforcement, Str :$launcher, Str :$cmd = '') is export {
    my $f = checks-record($root) // return;
    $f.parent.mkdir;
    $f.spurt(json-encode(%( schema => 'iz4-checks/2', at => DateTime.now.utc.Str, tree => $tree, checks => @checks.List,
                             enforcement => %enforcement, launcher => ($launcher // ''), cmd => $cmd )));
}

#| The content id Git would give a file as it is now; '' when it is gone.
sub blob-of(IO::Path $f --> Str) {
    return '' unless $f.f;
    my ($rc, $out, $) = git($f, 'hash-object', '--', $f.Str);
    $rc == 0 ?? $out.trim !! '';
}

#| The last run, if it still speaks for this tree: the tree is the same,
#| file for file.  Returns the record (checks and when), else nothing.
sub last-run(IO::Path $root, Str :$tree = tree-id($root) --> Hash) is export {
    my $f = checks-record($root);
    return %() unless $f.defined && $f.f;
    my %rec = (try Rakudo::Internals::JSON.from-json($f.slurp)) // return %();
    return %() unless (%rec<tree> // '') eq $tree && $tree ne '';
    %rec;
}
sub recorded-checks(IO::Path $root --> List) is export { (last-run($root)<checks> // ()).list }
