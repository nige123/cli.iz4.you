# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Gate;

#| The gate: does a change alter what this software has committed to?
#|
#| It compares two snapshots, a base tree and a candidate tree, never the
#| working directory: the staged index against HEAD, or two revisions for
#| CI.  From the two trees it reads the IZ4 and the tests that name
#| invariants, and reports what changed in plain categories:
#|
#|   commitments   IS FOR WHAT, IS FOR WHO, one of the project's own
#|                 promises added, revised or removed, what a change to
#|                 one requires raised or lowered, the foundation altered,
#|                 the file invalid or gone, a retired name reused, or a
#|                 file going back to an earlier form.
#|   protections   a test naming an invariant removed, no longer naming
#|                 it, or carrying a new skip marker
#|   checks        the tests naming invariants, run from the candidate
#|                 tree, each passed, failed, timed out or not runnable
#|   touches       which invariants the diff mentions by their own words
#|                 (a pointer for a person, never a finding)
#|
#| The outcome is one of five words with a stable exit code under
#| --enforce: pass, agreement-required, blocked, unassessed, error.  A
#| commitment or protection change needs a person's agreement; the gate
#| can recognise one only as a detached approval bound to this repository,
#| this base, this exact candidate tree and this exact proposal, so a
#| receipt can never sit inside the tree it approves.  A terminal yes is
#| recorded as such and counts for local checks; a protected boundary
#| accepts only an approval signed by a key in its own allowed-signers
#| file, which the candidate cannot edit.  The foundation is never
#| approvable: altering it is blocked.
#|
#| An invariant is compared by its name and nothing else.  Where it sits
#| in the file is presentation: moving it changes no commitment.  The
#| same name with different words is a revision.  A new name is a new
#| commitment, even with the same words, and the old name's going is a
#| withdrawal: both are shown, and a person agrees to both.
#|
#| The checks run in an export of the candidate tree with the checkout's
#| ignored files (installed dependencies, local configuration) linked in:
#| tracked content from the snapshot, environment from the machine.  A
#| test that cannot start for want of a dependency is unassessed, never a
#| failure: the gate reports what it could not look at as exactly that.
#|
#| Trust boundary: everything here runs with the caller's authority.  A
#| local hook can be skipped and a local approval can be written by
#| whoever has the shell, so the gate's word is only as trustworthy as
#| the installation that runs it.  Protection comes from running it again
#| at an acceptance boundary (a required CI check on the protected branch,
#| a server-side hook) from an installation and an allowed-signers file
#| the candidate cannot change.  The gate says which tier it ran in and
#| never claims the other.

use IZ4::Settings;
use IZ4;
use IZ4::Intent::Document;
use IZ4::Git;
use IZ4::Gate::Evidence;
use IZ4::Register;        # json-encode, json-field
use IZ4::Gate::Review;     # touched-invariants
use IZ4::Gate::Words;
use IZ4::Words;

constant GATE-SCHEMA     is export = 'iz4-gate/2';
constant PROPOSAL-SCHEMA is export = 'iz4-proposal/2';
constant APPROVAL-SCHEMA is export = 'iz4-approval/1';
constant APPROVAL-REFS   is export = 'refs/iz4/approvals/';
constant SIGN-NAMESPACE  is export = 'iz4-approval';

#| The outcomes, and the exit code each has under --enforce.  Advisory
#| mode prints the same outcome and exits 0 for all but error.
constant %EXIT-CODE is export = (pass => 0, error => 1, 'agreement-required' => 2, blocked => 3, unassessed => 4);
constant @REJECTS   is export = <agreement-required blocked unassessed error>;

constant @BLOCKING-KINDS  = <invalid foundation reused-name format-regressed>;
constant @AGREEMENT-KINDS = <purpose people added revised removed removed-file named format-migrated reach-added protection>;
constant @PROTECTION-AGREEMENT-KINDS = <protection-removed protection-unlinked protection-weakened protection-rewritten>;
#| Protection changes that ask nobody: a tidy, or checks added with every
#| existing line kept.  They are reported, never put to a person.
constant @QUIET-PROTECTION-KINDS is export = <protection-changed protection-extended>;

sub gate-error(Str $message) { X::IZ4.new(:$message).throw }

# git() takes a file and runs in its parent, so any path under the root does
sub g(IO::Path $root, *@args) { git($root.add(ROOT-NAME), |@args) }

# ------------------------------------------------------------- snapshots

#| Which two trees to compare.  Staged: the index as a tree against
#| HEAD's tree (or none when HEAD is unborn).  Revisions: a candidate
#| revision's tree against an explicit base, its first parent, or none.
#| The repository identity is its root commit, the same in every clone.
sub snapshots(IO::Path $root, Bool :$staged = False, Str :$base, Str :$candidate --> Hash) is export {
    $candidate.defined ?? two-revisions($root, $candidate, $base) !! the-index-against-head($root);
}

#| A revision's tree, or nothing where it is not a revision here.
sub tree-of(IO::Path $root, Str $revision --> Str) {
    my ($rc, $out, $) = g($root, 'rev-parse', '--verify', '--quiet', $revision ~ '^{tree}');
    $rc == 0 ?? $out.trim !! Str;
}

sub the-index-against-head(IO::Path $root --> Hash) {
    my ($rc, $out, $err) = g($root, 'write-tree');
    gate-error(phrase('gate.the-index-cannot-be-a-tree', why => $err.trim.lines.head // phrase('gate.unmerged-entries'))) if $rc != 0;
    my %s = candidate => $out.trim, candidate_ref => 'index', selection => 'staged';
    my $head = tree-of($root, 'HEAD');                  # none while HEAD is unborn
    %s<base>       = $head if $head.defined;
    %s<base_ref>   = $head.defined ?? 'HEAD' !! 'none';
    %s<repository> = root-commit($root, 'HEAD');
    %s;
}

sub two-revisions(IO::Path $root, Str $candidate, Str $base --> Hash) {
    my $tree = tree-of($root, $candidate) // gate-error(phrase('gate.not-a-revision-here', which => 'candidate', ref => $candidate));
    my %s = the-base-of($root, $candidate, $base);
    %s<candidate>     = $tree;
    %s<candidate_ref> = $candidate;
    %s<selection>     = 'revisions';
    %s<repository>    = root-commit($root, $candidate);
    %s;
}

#| What a candidate revision is compared with: the base named, nothing
#| when 'none' is asked for, else its first parent, and nothing for a root
#| commit.
sub the-base-of(IO::Path $root, Str $candidate, Str $base --> Hash) {
    return %( base_ref => 'none' ) if $base.defined and $base eq 'none';
    if $base.defined {
        my $tree = tree-of($root, $base) // gate-error(phrase('gate.not-a-revision-here', which => 'base', ref => $base));
        return %( base => $tree, base_ref => $base );
    }
    my $parent = tree-of($root, $candidate ~ '^1');
    $parent.defined ?? %( base => $parent, base_ref => $candidate ~ '^1' ) !! %( base_ref => 'none' );
}

#| Which of these paths the working tree holds differently from the index:
#| edited or deleted and not staged, or never added.  A staged change leaves
#| them out, so the gate did not judge them, and a pass must not read as if
#| it had.  The paths are as given, relative to the IZ4's directory.
sub unstaged-of(IO::Path $root, @paths --> List) is export {
    my @want = @paths.grep(*.defined).unique;
    return () unless @want;
    my ($rc, $out, $) = g($root, 'diff', '--name-only', '--relative', '--', |@want);
    my @found = $rc == 0 ?? $out.lines !! ();
    ($rc, $out, $) = g($root, 'ls-files', '--others', '--exclude-standard', '--', |@want);
    @found.append: $out.lines if $rc == 0;
    my %found = @found.map({ $_ => True });
    @want.grep({ %found{$_} }).List;
}

#| The tree to compare from: the base, or the empty tree when there is none.
sub from-tree(IO::Path $root, Str $base --> Str) {
    return $base if $base.defined and $base eq none('none', '');
    my ($rc, $out, $) = g($root, 'hash-object', '-t', 'tree', '/dev/null');
    $out.trim;
}

#| What changed in one file between two trees, as the removed and added
#| lines alone ('- old', '+ new'), in the order they come.  It is what a
#| person is shown before they are asked about the change.  Empty when the
#| file reads the same in both or cannot be compared.
sub changed-lines(IO::Path $root, Str $base, Str $candidate, Str $file --> List) is export {
    my ($rc, $out, $) = g($root, 'diff', '--no-color', '--no-ext-diff', '-U0', from-tree($root, $base), $candidate, '--', $file);
    return () if $rc != 0;
    $out.lines.grep({ $_ ~~ /^ <[+-]> / && $_ !~~ /^ [ '+++' | '---' ] / })
        .map({ .substr(0, 1) ~ ' ' ~ .substr(1).trim }).grep({ .chars > 2 }).List;
}

#| The whole change to these files between two trees, as Git shows it.
sub whole-change(IO::Path $root, Str $base, Str $candidate, @files --> Str) is export {
    my ($rc, $out, $) = g($root, 'diff', '--no-color', '--no-ext-diff', '-U3', from-tree($root, $base), $candidate, '--', |@files);
    $rc == 0 ?? $out !! '';
}

#| The unstaged paths, as a person reads them.
sub unstaged-words(@paths --> Str) is export {
    my @p = @paths.head(UNSTAGED-PATHS-SHOWN);
    my $more = @paths - @p;
    not-staged(@p, $more, +@paths);
}

#| A candidate may be a bare tree (a driver's worktree id), which has no
#| history of its own: the repository is then HEAD's, as for a staged change.
sub root-commit(IO::Path $root, Str $rev --> Str) {
    my ($rc, $out, $) = g($root, 'rev-list', '--max-parents=0', $rev);
    my $found-none = $rc != 0 || $out.trim eq '';
    ($rc, $out, $) = g($root, 'rev-list', '--max-parents=0', 'HEAD') if $found-none and $rev ne 'HEAD';
    $rc == 0 && $out.trim ne '' ?? $out.lines.sort.head.trim !! 'unborn';
}

#| One file from a tree, or Nil when the tree has none.
sub tree-file(IO::Path $root, Str $tree, Str $path --> Str) is export {
    my ($rc, $out, $) = g($root, 'show', "$tree:$path");
    $rc == 0 ?? $out !! Str;
}

#| A tree checked out into a fresh temporary directory, through a
#| temporary index, so nothing in the working directory is read.
sub export-tree(IO::Path $root, Str $tree, Bool :$tests-only = False --> IO::Path) is export {
    my $tag   = "iz4-gate-{$*PID}-{(^1_000_000).pick}";
    my $dir   = $*TMPDIR.add($tag);
    my $index = $*TMPDIR.add("$tag.index");
    $dir.mkdir;
    my &git-there = git-through-an-index($root, $index);
    my ($rc, $, $err) = git-there('read-tree', $tree);
    try $index.unlink if $rc != 0;
    gate-error(phrase('gate.cannot-read-tree', tree => $tree, why => $err.trim.lines.head // '')) if $rc != 0;

    my $problem = $tests-only ?? check-out-the-tests(&git-there, $tree, $dir) !! check-out-everything(&git-there, $tree, $dir);
    try $index.unlink;
    gate-error($problem) if $problem;
    $dir;
}

#| Git, pointed at a temporary index through the environment of these
#| calls alone.  The process's own environment is never changed: a
#| GIT_INDEX_FILE left set would send every later git command, here or in
#| a linked test, to an index that is not the repository's.
sub git-through-an-index(IO::Path $root, IO::Path $index --> Callable) {
    my %env = %*ENV, GIT_INDEX_FILE => $index.Str;
    sub (*@args) {
        my $p = try run 'git', '-C', $root.Str, |@args, :out, :err, :%env;
        return (127, '', phrase('gate.no-git')) without $p;
        my $o = $p.out.slurp(:close);
        my $e = $p.err.slurp(:close);
        ($p.exitcode, $o, $e);
    };
}

#| Only the files that could be tests: enough to see which invariants have
#| a test naming them, without writing a whole tree to disk.  Says what
#| went wrong, or nothing.
sub check-out-the-tests(&git-there, Str $tree, IO::Path $dir --> Str) {
    my ($rc, $out, $err) = git-there('ls-tree', '-r', '--name-only', $tree);
    return phrase('gate.cannot-list-tree', tree => $tree, why => $err.trim.lines.head // '') if $rc != 0;
    for $out.lines.grep({ is-test-path($_) }).rotor(200, :partial) -> @some {
        ($rc, $, $err) = git-there('checkout-index', '-f', '--prefix=' ~ $dir.Str ~ '/', '--', |@some);
        return phrase('gate.cannot-check-out-tests-of', tree => $tree, why => $err.trim.lines.head // '') if $rc != 0;
    }
    '';
}

sub check-out-everything(&git-there, Str $tree, IO::Path $dir --> Str) {
    my ($rc, $, $err) = git-there('checkout-index', '-a', '-f', '--prefix=' ~ $dir.Str ~ '/');
    $rc == 0 ?? '' !! phrase('gate.cannot-check-out', tree => $tree, why => $err.trim.lines.head // '');
}

#| Remove an exported tree.  A symbolic link is only ever unlinked, never
#| followed: the links made by link-environment point into the real
#| checkout, and nothing there may be touched.
sub rm-tree(IO::Path $dir) is export {
    return if $dir.l;                 # never descend through a link, whatever called us
    return unless $dir.e;
    for $dir.dir -> $e {
        if $e.l        { try $e.unlink }
        elsif $e.d     { rm-tree($e) }
        else           { try $e.unlink }
    }
    try $dir.rmdir;
}

#| The candidate's environment.  An exported tree holds the tracked files
#| and nothing else, so a test there finds no installed dependencies, no
#| local configuration, none of what .gitignore keeps out of Git.  Those
#| ignored files are not part of any candidate, they are the machine's
#| environment, so each is linked into the exported tree from the checkout:
#| the tracked files come from the snapshot, the environment from here.
#| Untracked files that are not ignored are left out on purpose: a commit
#| would not carry them either.  Returns how many were linked.
sub link-environment(IO::Path $root, IO::Path $dir --> Int) is export {
    my ($rc, $out, $) = g($root, 'ls-files', '--others', '--ignored', '--exclude-standard', '--directory');
    return 0 if $rc != 0;
    my $n = 0;
    for $out.lines.head(ENVIRONMENT-PATHS-READ) -> $line {
        my $rel = $line.subst(/ '/' $/, '');
        next if $rel eq any('', '.git');
        next if $rel.starts-with('.git/');
        my $src = $root.add($rel);
        my $dst = $dir.add($rel);
        next unless $src.e;
        next if $dst.e or $dst.l;
        try $dst.parent.mkdir;
        $n++ if try $src.absolute.IO.symlink($dst);
    }
    $n;
}

# ----------------------------------------------------------- commitments

sub norm(Str $s --> Str) { ($s // '').words.join(' ') }

#| Sort identities the way a person reads them: alphabetically.
sub by-identity(@ids --> List) { @ids.sort.List }

#| How a base's invariants correspond to a candidate's: identity => identity.
#| The same name is the same invariant.
sub correspondence(IZ4::Intent::Document $base, IZ4::Intent::Document $cand --> Hash) is export {
    my %m;
    return %m unless $base.defined;
    return %m unless $cand.defined;
    my @b = $base.invariants.grep(*.id.defined);
    my @c = $cand.invariants.grep(*.id.defined);
    for @b -> $old { %m{$old.id} = $old.id if @c.first({ .id eq $old.id }).defined }
    %m;
}

#| What the candidate IZ4 commits to that the base did not, or no longer
#| does.  Each change is a hash with a kind, the invariant's identity and
#| the exact before/after wording.  Blocking kinds (invalid, foundation,
#| reused-name, format-regressed) are never approvable; the others need a
#| person's agreement.
sub commitment-changes(IZ4::Intent::Document $was, IZ4::Intent::Document $cand, Str :$base-source = '' --> List) is export {
    my @changes;
    without $cand {
        @changes.push: %( kind => 'removed-file', detail => phrase('gate.the-iz4-is-gone') ) if $was.defined;
        return @changes;
    }
    # A file only moves forward.  Going back from cards is never agreed to.
    # Arriving at cards from a form nothing here reads is one change a person
    # agrees to, and every promise is put to them, as there is no before to
    # compare it with.
    if $was.defined and ($was.form, $cand.form) eqv ('card', 'earlier') {
        @changes.push: %( kind   => 'format-regressed',
                          detail => phrase('gate.back-to-an-earlier-form') );
        return @changes;
    }
    my $migrating = $was.defined && $was.form eq 'earlier' && $cand.form eq 'card';
    my $base = $migrating ?? IZ4::Intent::Document !! $was;
    @changes.push: the-move-to-cards() if $migrating and $cand.foundation-intact;
    @changes.push: %( kind => 'invalid', detail => $cand.errors.map(*.Str).join('; ') ) unless $cand.ok;
    @changes.push: %( kind => 'foundation', detail => $cand.foundation-status ) unless $cand.foundation-intact;
    @changes.append: changes-of-purpose-and-people($base, $cand);
    @changes.append: changes-to-the-invariants($base, $cand);
    @changes;
}

sub the-move-to-cards(--> Hash) {
    %(
        kind   => 'format-migrated',
        title  => phrase('gate.the-move-to-cards'),
        before => phrase('gate.an-unread-earlier-form'),
        after  => as-foundation-cards(foundation-ids(), FOUNDATION-CARD-DIGEST.substr(0, SHORT-ID)),
        detail => phrase('gate.every-promise-is-new'),
    );
}

sub changes-of-purpose-and-people($base, $cand --> List) {
    my @changes;
    my $purpose-was = $base.defined ?? norm($base.for-what) !! '';
    my $purpose-now = norm($cand.for-what);
    @changes.push: %( kind => 'purpose', before => $purpose-was, after => $purpose-now ) if $purpose-was ne $purpose-now;
    my $people-were = $base.defined ?? norm($base.for-who) !! '';
    my $people-now  = norm($cand.for-who);
    @changes.push: %( kind => 'people', before => $people-were, after => $people-now ) if $people-were ne $people-now;
    @changes;
}

#| Each named invariant that was added, revised or removed, in the order a
#| person reads names; then any the candidate has not named yet.
sub changes-to-the-invariants($base, $cand --> List) {
    my %before  = $base.defined ?? $base.invariants.grep(*.id.defined).map({ .id => $_ }) !! ();
    my %after   = $cand.invariants.grep(*.id.defined).map({ .id => $_ });
    my %kept    = correspondence($base, $cand);
    my @retired = $base.defined ?? |$base.retired !! ();
    my @changes;
    for by-identity(%after.keys) -> $id {
        @changes.push: $_ with what-became-of($id, %before, %after, @retired);
    }
    for by-identity(%before.keys) -> $id {
        @changes.push: the-removal-of($id, %before{$id}) unless %kept{$id}:exists;
    }
    for $cand.unnamed-invariants -> $inv {
        @changes.push: %( kind          => 'added',
                          after         => norm($inv.text),
                          after_because => norm($inv.because),
                          detail        => phrase('gate.it-has-no-name') );
    }
    @changes;
}

#| What happened to one of the candidate's invariants: revised, new, or a
#| retired name used again.  Nothing when it reads as it did.
sub what-became-of(Str $id, %before, %after, @retired) {
    my $now = %after{$id};
    return the-revision-of($id, %before{$id}, $now) if %before{$id}:exists;
    return %( kind   => 'reused-name',
              :$id,
              after  => norm($now.text),
              detail => phrase('gate.a-retired-name', id => $id) )
        if @retired.first(* eq $id).defined;
    the-addition-of($id, $now, %before, %after);
}

sub the-revision-of(Str $id, $old, $now) {
    return Nil if $old.canonical eq $now.canonical;
    my %revised =
        kind           => 'revised',
        id             => $id,
        before         => norm($old.text),
        after          => norm($now.text),
        before_because => norm($old.because),
        after_because  => norm($now.because),
        before_digest  => invariant-digest-of($old),
        after_digest   => invariant-digest-of($now);
    return %revised unless $now.reach.defined;
    %revised<before_reach> = norm($old.reach // '');
    %revised<after_reach>  = norm($now.reach);
    %revised;
}

sub the-addition-of(Str $id, $now, %before, %after --> Hash) {
    my %added = kind => 'added', :$id, after => norm($now.text), after_because => norm($now.because), digest => invariant-digest-of($now);
    %added<after_reach> = norm($now.reach) if $now.reach.defined;
    # the same words under a new name: say so, and still treat it as new
    my $twin = %before.values.first({ !(%after{.id}:exists) && norm(.text) eq norm($now.text) });
    %added<detail> = phrase('gate.the-same-words-as', twin => $twin.id) if $twin.defined;
    %added;
}

sub the-removal-of(Str $id, $old --> Hash) {
    my %removed = kind => 'removed', :$id, before => norm($old.text), before_because => norm($old.because);
    %removed<before_reach> = norm($old.reach) if $old.reach.defined;
    %removed;
}

# ----------------------------------------------------------- protections

my regex skip-marker {
    :i [ 'skip' | 'todo' | 'xit(' | 'xdescribe(' | 'xtest(' | 'it.skip' | 'test.skip' | 'describe.skip'
       | 'pytest.mark.skip' | 'pytest.mark.xfail' | 't.Skip' | '#[ignore]' | 'plan skip_all' ]
}

#| A test file without its comments and layout: what it asserts.  Two
#| files with the same substance differ only in comments or whitespace, so
#| a tidy is not a question; a change to what is asserted is.
sub substance(Str $text --> Str) {
    $text.lines.map(*.trim).grep({ $_ ne '' && !.starts-with('#') }).map({ .subst(/\s+/, ' ', :g) }).join("\n")
}

#| Whether the candidate only adds to a test: every line it had is still
#| there, in order, and nothing added could stop it early or fence off
#| what was there.  Each run of added lines must balance its brackets (so
#| it cannot open a block around old lines), and none may skip, exit,
#| return, end the plan, end the file, open an indented block, or replace
#| a routine.  Anything else is a rewrite, and a person is asked.
my regex stopper {
    :i [ <skip-marker> | « [ 'exit' | 'return' | 'done_testing' | 'done-testing' | 'plan' | 'BAIL_OUT' | 'bail-out'
                         | 'last' | 'next' | 'goto' | 'die' | 'throw' | 'raise' | 'eval' | 'monkeypatch' | 'mock' | 'local'
                         | 'sub' | 'def' | 'function' | 'lambda' | 'if' | 'unless' | 'while' | 'until' | 'for' | 'foreach' | 'with' | 'else' | 'elsif' | 'elif' ] »
       | '__END__' | '__DATA__' | '=begin' | '=pod' | '=cut' | '=finish' | 'process.exit' | 'sys.exit' | 'os.Exit' | 'SkipNow'
       | '*' \w+ \s* '=' | ':' \s* $ ]
}

#| A line with its quoted text taken out, so the words of a test's name
#| ("for nine years", "if it fails") are not read as code.
sub without-strings(Str $l --> Str) {
    $l.subst(/ "'" [ <-['\\]> | '\\' . ]* "'" /, "''", :g)
      .subst(/ '"' [ <-["\\]> | '\\' . ]* '"' /, '""', :g)
      .subst(/ « 'q' 'q'? '{' <-[{}]>* '}' /, "''", :g);
}

sub extended-only(Str $old, Str $new --> Bool) {
    return False if $old eq $new;
    my @o = $old.lines; my @n = $new.lines;
    my $i = 0;
    my @runs; my @run;
    for @n -> $l {
        if $i < @o and $l eq @o[$i] { $i++; @runs.push(@run.List) if @run; @run = (); }
        else { @run.push($l) }
    }
    @runs.push(@run.List) if @run;
    return False if $i < @o;                          # a line it had is gone or changed
    for @runs -> @raw {
        my @r = @raw.map(&without-strings);
        return False if @r.first({ $_ ~~ &stopper });
        my $t = @r.join("\n");
        for <( ) [ ] { }> -> $open, $close { return False unless $t.comb($open) == $t.comb($close) }
    }
    True;
}

#| What happened to the tests that name invariants, between the two
#| trees: removed, no longer naming the invariant, carrying a new skip
#| marker (weakened, as a suspicion), or merely changed.
sub protection-changes(IZ4::Intent::Document $base, IO::Path $base-dir, IZ4::Intent::Document $cand, IO::Path $cand-dir --> List) is export {
    return () without $base;
    return () without $cand;
    my %was  = evidence-for($base, $base-dir);
    my %now  = evidence-for($cand, $cand-dir);
    my %kept = correspondence($base, $cand);
    my @changes;
    for by-identity(%was<state>.keys) -> $was-id {
        next unless %was<state>{$was-id} eq 'named';
        my $id = %kept{$was-id} // next;                        # its removal is the commitment change
        my @before = |(%was<files>{$was-id} // ());
        my @after  = |(%now<files>{$id} // ());
        @changes.append: changes-to-its-tests($id, @before, @after, :state-now(%now<state>{$id} // 'none'), :$base-dir, :$cand-dir);
    }
    @changes;
}

#| What happened to the tests that named one invariant.
sub changes-to-its-tests(Str $id, @before, @after, Str :$state-now!, IO::Path :$base-dir!, IO::Path :$cand-dir! --> List) {
    my @changes;
    if $state-now ne 'named' {
        @changes.push: %( kind   => 'protection-removed',
                          :$id,
                          files  => @before.List,
                          detail => phrase('gate.its-test-is-gone', id => $id, state => $state-now) );
        return @changes;
    }
    for @before -> $file {
        @changes.push: $_ with what-became-of-a-test($id, $file, @after, :$base-dir, :$cand-dir);
    }
    @changes;
}

#| One test file that named the invariant: no longer naming it, weakened,
#| extended, rewritten, or changed in comments and layout only.  Nothing
#| when it reads the same in both trees.
sub what-became-of-a-test(Str $id, $file, @after, IO::Path :$base-dir!, IO::Path :$cand-dir!) {
    my sub change(Str $kind, Str $detail) { %( :$kind, :$id, files => ($file,).List, :$detail ) }
    return change('protection-unlinked', phrase('gate.no-longer-names', file => $file, id => $id)) if $file ∉ @after;

    my $old = (try $base-dir.add($file).slurp) // '';
    my $new = (try $cand-dir.add($file).slurp) // '';
    return Nil if $old eq $new;
    my $it-had = $old.lines.Set;
    my $skip   = $new.lines.grep({ $_ ∉ $it-had }).first({ $_ ~~ &skip-marker });
    return change('protection-weakened', phrase('gate.gained-a-skip', file => $file, line => $skip.trim.substr(0, SKIP-LINE)))
        if $skip.defined;
    return change('protection-extended', phrase('gate.only-gained-checks', file => $file))
        if extended-only(substance($old), substance($new));
    return change('protection-rewritten', phrase('gate.its-assertions-changed', file => $file, id => $id))
        if substance($old) ne substance($new);
    change('protection-changed', phrase('gate.only-comments-or-layout', file => $file));
}

# ---------------------------------------------------------------- checks

#| How to run one test file, by the repository's test language.  Empty
#| when no runner is known: the check is then reported as unassessed
#| rather than skipped, and IZ4_CHECK_CMD (with {file}) names one.
sub runner-for(Str $lang, Str $file, IO::Path $dir --> List) {
    given $lang {
        when 'raku'   { ('raku', '-I', 'lib', $file) }
        when 'perl'   { ('perl', '-Ilib', |($dir.add('local/lib/perl5').d ?? ('-Ilocal/lib/perl5',) !! ()), $file) }
        when 'python' { ('python3', '-m', 'pytest', '-q', $file) }
        when 'ruby'   { ('ruby', '-Ilib', '-Itest', $file) }
        when 'go'     { ('go', 'test', './' ~ $file.IO.parent.Str) }
        when 'sh'     { ('sh', $file) }
        default       { () }
    }
}

#| The line that says a test could not start for want of a dependency, in
#| the languages the gate runs; Nil when the output shows nothing of the kind.
sub missing-dependency(Str $output --> Str) is export {
    for $output.lines -> $l {
        return $l.trim.substr(0, DEPENDENCY-LINE) if $l ~~ /
            "Can't locate " \S+ ' in @INC'               # Perl
          | 'Could not find ' \S+ ' in:'                  # Raku
          | 'ModuleNotFoundError' | 'No module named '    # Python
          | 'Cannot find module'                          # Node
          | 'cannot load such file'                       # Ruby
        /;
    }
    Str;
}

sub text-of(Blob $b --> Str) { (try $b.decode('utf8')) // $b.decode('latin-1') }

#| Is this command there to run?  A name with a slash is a path; a bare
#| name is looked for along PATH (with the usual suffixes on Windows).
#| Asked before a check is started, so that a runner that is not installed
#| is reported as exactly that on every system, whatever its shell or
#| 'timeout' would have made of it.
sub have-command(Str $name --> Bool) is export {
    my @suffix = $*DISTRO.is-win ?? ('', '.exe', '.cmd', '.bat') !! ('',);
    if $name.contains('/') or $name.contains('\\') {
        return so @suffix.grep({ ($name ~ $_).IO.f });     # grep, not first: the matching suffix may be ''
    }
    my $sep = $*DISTRO.is-win ?? ';' !! ':';
    for (%*ENV<PATH> // '').split($sep).grep(*.chars) -> $dir {
        return True if @suffix.grep({ $dir.IO.add($name ~ $_).f });
    }
    False;
}

sub have-timeout(--> Bool) {
    return False if %*ENV<IZ4_NO_TIMEOUT>;      # macOS ships none; this lets any system take that path
    my $p = try run 'timeout', '--version', :out, :err;
    return False without $p;
    $p.out.slurp(:close); $p.err.slurp(:close);
    $p.exitcode == 0;
}

#| Run the tests naming invariants from the candidate tree, each file
#| once, with a timeout where the system has one.  A test that cannot be
#| run is unassessed, never passed.  &progress, when given, is told what
#| is happening as it happens, so a person waiting on a slow test sees
#| movement: once with kind 'begin' and the number of files, then for
#| each file 'start' and 'done' (with the check's outcome and seconds).
#| It is for the eye only: the results come back the same with or without it.
sub run-checks(IZ4::Intent::Document $cand, IO::Path $cand-dir, Int :$timeout = CHECK-TIMEOUT, Str :$cmd, Int :$jobs = check-jobs(), :&progress,
               :@only --> List) is export {
    return () without $cand;
    my $at-once = $jobs max 1;
    my $lock    = Lock.new;
    my sub tell(*%what) { with &progress { $lock.protect: { progress(%what) } } }

    my %names       = tests-that-name-invariants(evidence-for($cand, $cand-dir));
    my $language    = detect-language($cand-dir);
    my $has-timeout = have-timeout();
    my %env         = environment-without-git();
    my sub check-one(Str $file --> Hash) {
        my $began      = now;
        my @invariants = by-identity(%names{$file});
        tell(kind => 'start', :$file, :@invariants);
        my %check = run-one-test($file, $cand-dir, :@invariants, :$cmd, :$language, :$timeout, :$has-timeout, :%env);
        tell(kind => 'done', |%check, seconds => (now - $began).round(0.1));
        %check;
    }

    # Every test that names an invariant, or with @only, just the tests that
    # name one of those: a person asked about one promise.
    my @files = %names.keys.sort.grep({ !@only || %names{$_}.first(* eq any(@only)) });
    tell(kind => 'begin', files => @files.elems, jobs => $at-once) if @files;

    # The tests run a few at a time; the results come back in file order
    # whatever finished first.
    my @results;
    for @files.batch($at-once) -> @batch {
        @results.append: await @batch.map(-> $file { start { check-one($file) } });
    }
    run-the-failures-again-alone(@results, &check-one, &tell) if $at-once > 1;
    @results;
}

#| Each test file that names an invariant, and the invariants it names.
sub tests-that-name-invariants(%evidence --> Hash) {
    my %names;
    for %evidence<state>.keys -> $id {
        next unless %evidence<state>{$id} eq 'named';
        %names{$_}.push(~$id) for |(%evidence<files>{$id} // ());
    }
    %names;
}

#| Inside a Git hook, Git exports where its index and repository are
#| (GIT_INDEX_FILE and friends).  A test that runs git itself must not
#| inherit them: it would read or write this repository's index.
sub environment-without-git(--> Hash) {
    %( %*ENV.grep({ .key ne any(<GIT_INDEX_FILE GIT_DIR GIT_WORK_TREE GIT_PREFIX GIT_COMMON_DIR
                                   GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_NAMESPACE>) }) );
}

#| Run one test file and say how it went.  A test that cannot be run is
#| unassessed, never passed.
sub run-one-test(Str $file, IO::Path $dir, :@invariants, Str :$cmd, Str :$language, Int :$timeout, Bool :$has-timeout, :%env --> Hash) {
    my $its-language = file-language($dir.add($file)) // $language;
    my @argv = $cmd.defined
        ?? $cmd.subst('{file}', $file, :g).words
        !! runner-for($its-language, $file, $dir);
    my %check = :$file, invariants => @invariants.List, timeout_applied => $has-timeout;
    my sub unassessed(Str $detail --> Hash) { %( |%check, outcome => 'unassessed', :$detail ) }
    return unassessed(no-runner-for($its-language)) unless @argv;
    return unassessed(phrase('gate.could-not-run', command => @argv[0], why => 'not found')) unless have-command(@argv[0]);

    my @run = $has-timeout ?? ('timeout', $timeout.Str, |@argv) !! @argv;
    my $p = try run |@run, :cwd($dir.Str), :env(%env), :out, :err, :bin;
    return unassessed(phrase('gate.could-not-run', command => @argv[0], why => 'not found')) without $p;
    # a test may print anything; bytes that are not UTF-8 must not stop the gate
    my $out = text-of($p.out.slurp(:close));
    my $err = text-of($p.err.slurp(:close));
    %( |%check, |how-it-went($p.exitcode, $out, $err, :command(@argv[0]), :$has-timeout, :$timeout) );
}

#| What a finished run shows: it timed out, it could not start, or it
#| passed or failed, with what it said.
#| Whether the command that runs a test could not be found: the shell says
#| 127, or it failed saying nothing but 'not found'.
sub the-runner-was-not-found(Int $exit, Str $out, Str $err --> Bool) {
    return True if $exit == 127;
    return False if $exit == 0;
    return False if $out ne '';
    $err.contains('not found');
}

sub how-it-went(Int $exit, Str $out, Str $err, Str :$command!, Bool :$has-timeout, Int :$timeout --> Hash) {
    return %( outcome => 'timeout', detail => phrase('gate.no-result-within', seconds => $timeout) ) if $has-timeout and $exit == 124;
    return %( outcome => 'unassessed', detail => phrase('gate.could-not-run', command => $command, why => $err.trim.lines.head // 'not found') )
        if the-runner-was-not-found($exit, $out, $err);
    # the test never ran: its environment is incomplete.  That is a gap in
    # what the gate could look at, not a finding about the code.
    my $missing = $exit != 0 ?? missing-dependency($err ~ $out) !! Str;
    return %( outcome => 'unassessed', detail => a-dependency-is-missing($missing) )
        if $missing;
    return %( outcome => 'passed', detail => '' ) if $exit == 0;
    # what went wrong, stderr first: the last lines of a test's standard output are usually its passing ones
    my @said = ($err.lines.grep(*.trim ne '').tail(3), $out.lines.grep(*.trim ne '').tail(2)).flat;
    %( outcome => 'failed', detail => @said.join(' | ').substr(0, CHECK-DETAIL) );
}

#| Tests that share a database or a port collide when run together.  A
#| test that failed beside the others is run again alone before anything
#| is called broken: if it passes then, the promise held and the tests
#| collided, and the result says both.  A test that fails alone has failed.
sub run-the-failures-again-alone(@results, &check-one, &tell) {
    my @failed = @results.grep({ .<outcome> eq 'failed' });
    return unless @failed;
    tell(kind => 'retry', files => @failed.elems);
    for @failed -> %first {
        my %alone = check-one(%first<file>);
        next unless %alone<outcome> eq 'passed';
        %alone<alongside> = 'failed';
        %alone<detail>    = phrase('gate.failed-beside-the-others');
        for @results.kv -> $i, %check { @results[$i] = %alone if %check<file> eq %first<file> }
    }
}

#| How many protecting tests run at once: IZ4_JOBS for this run, else the
#| repository's own 'git config iz4.jobs' (in .git/config, outside every
#| tree, like iz4.checkCmd), else :default.  The gate, which holds
#| commits, defaults to one: running tests in parallel under Raku++ once
#| produced an intermittent error in the benchmark, and a gate that
#| sometimes errs is worse than one that is sometimes slow.  'iz4 status',
#| which advises and reuses a run while the tree is unchanged, defaults to
#| eight and runs any failure again alone.  A repository whose tests
#| collide says 'git config iz4.jobs 1' once, and every command honours it.
#| Whether a setting says a whole number of jobs, one or more.
sub is-a-count(Str $setting --> Bool) {
    return False unless $setting ~~ /^ \d+ $/;
    $setting > 0;
}

sub check-jobs(IO::Path :$root, Int :$default = GATE-JOBS --> Int) is export {
    my $j = %*ENV<IZ4_JOBS> // '';
    if $root.defined and not is-a-count($j) {
        my ($rc, $out, $) = git($root.add(ROOT-NAME), 'config', '--get', 'iz4.jobs');
        $j = $rc == 0 ?? $out.trim !! '';
    }
    is-a-count($j) ?? $j.Int !! $default;
}

# -------------------------------------------------------------- proposal

#| What a person is asked to agree to: the commitment and protection
#| changes, bound to the repository, base and candidate trees.
sub proposal(%snap, @changes, @protections --> Hash) is export {
    %(
        schema      => PROPOSAL-SCHEMA,
        repository  => %snap<repository>,
        base        => %snap<base> // 'none',
        candidate   => %snap<candidate>,
        changes     => @changes.List,
        protections => @protections.grep({ .<kind> ∉ @QUIET-PROTECTION-KINDS }).List,
    );
}

#| The digest an approval binds to: the changes and protections only, so
#| the same proposal on the same trees always has the same digest.
sub proposal-digest(%p --> Str) is export {
    sha256-text(json-encode(%( changes => %p<changes>, protections => %p<protections> )));
}

sub needs-agreement(%p --> Bool) is export {
    so %p<changes>.grep({ .<kind> eq any(@AGREEMENT-KINDS) }) || %p<protections>.grep({ .<kind> eq any(@PROTECTION-AGREEMENT-KINDS) });
}

sub is-blocked(%p --> Bool) is export {
    so %p<changes>.grep({ .<kind> eq any(@BLOCKING-KINDS) });
}

#| The heading word a proposal line gives an invariant, for a project's own
#| and for the foundation, as a reader of a change log, not of the file,
#| sees them.
sub shown($id --> Str) { promise-shown($id) }

#| The proposal as a person reads it.
sub proposal-lines(%p --> List) is export {
    my @lines;
    @lines.append: lines-for-a-change($_) for |%p<changes>;
    @lines.push: phrase('gate.protection-line', id => .<id>, kind => .<kind>.subst('protection-', ''), detail => .<detail>) for |%p<protections>;
    @lines;
}

sub lines-for-a-change(%c --> List) {
    given %c<kind> {
        when 'purpose'         { (phrase('gate.is-for-what-changes'), phrase('gate.before-line', was => %c<before> || phrase('gate.nothing-before')), phrase('gate.after-line', now => %c<after>)) }
        when 'people'          { (phrase('gate.is-for-who-changes'), phrase('gate.before-line', was => %c<before> || phrase('gate.nothing-before')), phrase('gate.after-line', now => %c<after>)) }
        when 'protection'      { (phrase('gate.what-it-requires-changes', promise => shown(%c<id>)), phrase('gate.before-line', was => %c<before>), phrase('gate.after-line', now => %c<after>), "  {%c<detail>}") }
        when 'added'           { lines-for-an-addition(%c) }
        when 'revised'         { lines-for-a-revision(%c) }
        when 'removed'         { (phrase('gate.removed-line', promise => shown(%c<id>), was => %c<before>),) }
        when 'format-migrated' { (%c<title>, phrase('gate.before-line', was => %c<before>), phrase('gate.after-line', now => %c<after>), "  {%c<detail>}") }
        when 'removed-file'    { (phrase('gate.the-iz4-is-removed'),) }
        when 'invalid'         { (phrase('gate.does-not-parse', why => %c<detail>),) }
        when 'foundation'      { (phrase('gate.to-put-right', what => %c<detail>), phrase('gate.no-project-can-change-it')) }
        when 'reused-name' | 'format-regressed' { (phrase('gate.to-put-right', what => %c<detail>),) }
        default                { () }
    }
}

sub lines-for-an-addition(%c --> List) {
    my @lines = phrase('gate.added-line', promise => shown(%c<id>), now => %c<after>);
    @lines.push: "  WHEN {%c<after_reach>}" if %c<after_reach>;
    @lines.push: "  PROTECTS {%c<after_because>}" if %c<after_because>;
    @lines.push: "  {%c<detail>}" if %c<detail>;
    @lines.List;
}

sub lines-for-a-revision(%c --> List) {
    my @lines = phrase('gate.revised-line', promise => shown(%c<id>));
    @lines.push: phrase('gate.before-line', was => %c<before>) ~ (%c<before_because> ?? " PROTECTS {%c<before_because>}" !! '');
    @lines.push: phrase('gate.after-line', now => %c<after>) ~ (%c<after_because> ?? " PROTECTS {%c<after_because>}" !! '');
    @lines.push: "  WHEN before: {%c<before_reach> || '(none)'}", "  WHEN after:  {%c<after_reach>}"
        if %c<after_reach>.defined and %c<before_reach> ne %c<after_reach>;
    @lines.List;
}

# -------------------------------------------------------------- approval

#| An approval, bound to everything the agreement covers.  method is
#| 'terminal' (a person said yes at a terminal that ran iz4 approve) or
#| 'ssh-signature' (the same, signed with a key an acceptance boundary
#| can check against its allowed signers).
sub approval-body(%snap, Str $digest, Str :$by!, Str :$method!, Str :$note = '' --> Hash) is export {
    my %a =
        schema          => APPROVAL-SCHEMA,
        repository      => %snap<repository>,
        base            => %snap<base> // 'none',
        candidate       => %snap<candidate>,
        proposal_digest => $digest,
        approved_by     => $by,
        approved_at     => DateTime.now.utc.truncated-to('second').Str,
        method          => $method;
    %a<note> = $note if $note ne '';
    %a;
}

#| The bytes a signature covers: the approval without its signature field,
#| as canonical JSON (keys sorted).
sub signed-bytes(%approval --> Str) is export {
    my %body = %approval.grep({ .key ne 'signature' });
    json-encode(%body);
}

#| Sign with ssh-keygen -Y; returns the armoured signature.
sub sign-approval(%approval, IO::Path $key --> Str) is export {
    my $tmp = $*TMPDIR.add("iz4-approval-{$*PID}-{(^1_000_000).pick}");
    my $sig = ($tmp.Str ~ '.sig').IO;
    LEAVE { try $tmp.unlink; try $sig.unlink }
    $tmp.spurt(signed-bytes(%approval));
    my $p = try run 'ssh-keygen', '-Y', 'sign', '-f', $key.Str, '-n', SIGN-NAMESPACE, $tmp.Str, :out, :err;
    gate-error(phrase('gate.ssh-keygen-to-sign')) without $p;
    $p.out.slurp(:close);
    my $err = $p.err.slurp(:close);
    gate-error(phrase('gate.could-not-sign', why => $err.trim.lines.head // '')) if $p.exitcode != 0;
    $sig.slurp;
}

#| A leading ~ as a shell would have read it: a person who types
#| --sign=~/.ssh/key means their home directory.
sub home-path(Str $path --> IO::Path) is export {
    ($path.starts-with('~/') ?? $*HOME.add($path.substr(2)) !! $path.IO);
}

#| The allowed-signers file an approval will be judged against here:
#| the one named, else IZ4_APPROVERS, else the machine's own.
sub approvers-file(IO::Path $given? --> IO::Path) is export {
    return $given if $given.defined;
    with %*ENV<IZ4_APPROVERS> { return home-path($_) if .trim ne '' }
    my $own = $*HOME.add('.config/iz4/allowed_signers');
    $own.f ?? $own !! IO::Path;
}

# The public half of a key: the .pub beside it, or asked of ssh-keygen
# with an empty passphrase so it never stops to ask for one.
sub public-half(IO::Path $key --> Str) {
    my $pub = ($key.Str ~ '.pub').IO;
    return ($pub.slurp.words[1] // '') if $pub.f;
    my $p = try run 'ssh-keygen', '-y', '-P', '', '-f', $key.Str, :out, :err;
    return '' without $p;
    my $out = $p.out.slurp(:close); $p.err.slurp(:close);
    $p.exitcode == 0 ?? ($out.words[1] // '') !! '';
}

#| Who signs here, found so a person never has to say: the key and name
#| used last time (git config iz4.approveKey, iz4.approveAs), else the
#| key of their own that the allowed-signers file already lists, under
#| the name it lists it by.  Returns key, by and found (how), or nothing.
#| The key and name a person signed with last time, as Git remembers
#| them, while the key is still there.
sub the-key-used-last-time(IO::Path $anchor --> Hash) {
    my ($rc, $key, $) = git($anchor, 'config', 'iz4.approveKey');
    return Hash unless $rc == 0;
    my ($rc2, $as, $) = git($anchor, 'config', 'iz4.approveAs');
    return Hash unless $rc2 == 0;
    return Hash if $key.trim eq '';
    return Hash if $as.trim eq '';
    return Hash unless home-path($key.trim).f;
    %( key => home-path($key.trim), by => $as.trim, found => 'as last time' );
}

sub find-signer(IO::Path $root, IO::Path :$approvers --> Hash) is export {
    my $anchor = $root.add(ROOT-NAME);
    with the-key-used-last-time($anchor) { return $_ }
    my $file = approvers-file($approvers);
    my $dir  = (%*ENV<IZ4_SSH_DIR> // '') ne '' ?? %*ENV<IZ4_SSH_DIR>.IO !! $*HOME.add('.ssh');
    return %() unless $file.defined;
    return %() unless $file.f;
    return %() unless $dir.d;
    my %listed;                     # public key => the name it is listed under
    for $file.lines.grep({ .trim ne '' && !.starts-with('#') }) -> $l {
        my @w = $l.words;
        my $at = @w.first({ .starts-with('ssh-') || .starts-with('ecdsa-') || .starts-with('sk-') }, :k);
        %listed{@w[$at + 1]} //= @w[0].split(',')[0] if $at.defined and @w[$at + 1].defined;
    }
    for $dir.dir.grep({ .f && .extension ne 'pub' }).sort(*.basename) -> $k {
        next unless (try $k.lines.head // '') ~~ / 'PRIVATE KEY' /;
        my $pub = public-half($k);
        return %( key => $k, by => %listed{$pub}, found => "listed in {$file}" ) if $pub ne '' and (%listed{$pub}:exists);
    }
    %();
}

#| Remember who signed and with what, so the next approval asks nothing.
sub remember-signer(IO::Path $root, IO::Path $key, Str $by) is export {
    my $anchor = $root.add(ROOT-NAME);
    git($anchor, 'config', '--global', 'iz4.approveKey', $key.absolute);
    git($anchor, 'config', '--global', 'iz4.approveAs', $by);
}

#| Verify a signature against an allowed-signers file (the sshd format:
#| principal, options, key).  Returns '' when it verifies, else why not.
sub verify-signature(%approval, IO::Path $approvers --> Str) is export {
    return phrase('gate.no-signature') without %approval<signature>;
    return "allowed-signers file {$approvers} not found" unless $approvers.f;
    my $tag  = "iz4-verify-{$*PID}-{(^1_000_000).pick}";
    my $data = $*TMPDIR.add($tag);
    my $sig  = $*TMPDIR.add("$tag.sig");
    LEAVE { try $data.unlink; try $sig.unlink }
    $data.spurt(signed-bytes(%approval));
    $sig.spurt(%approval<signature>);
    my $p = try run 'ssh-keygen', '-Y', 'verify', '-f', $approvers.Str, '-I', %approval<approved_by>,
        '-n', SIGN-NAMESPACE, '-s', $sig.Str, :in, :out, :err;
    return phrase('gate.ssh-keygen-to-verify') without $p;
    $p.in.print($data.slurp);
    my $ = try $p.in.close;
    my $out = $p.out.slurp(:close);
    my $err = $p.err.slurp(:close);
    $p.exitcode == 0 ?? '' !! phrase('gate.does-not-verify', who => %approval<approved_by>, why => ($err ~ $out).trim.lines.head // '');
}

#| Store an approval outside every tree: a blob under
#| refs/iz4/approvals/<candidate tree>.  Returns the ref name.
sub store-approval(IO::Path $root, %approval --> Str) is export {
    my $p = run 'git', '-C', $root.Str, 'hash-object', '-w', '--stdin', :in, :out, :err;
    $p.in.print(json-encode(%approval) ~ "\n");
    my $ = try $p.in.close;
    my $blob = $p.out.slurp(:close).trim;
    $p.err.slurp(:close);
    gate-error(phrase('gate.git-could-not-store')) unless $blob ~~ /^ <[0..9a..f]> ** 40..64 $/;
    my $ref = APPROVAL-REFS ~ %approval<candidate>;
    my ($rc, $, $err) = g($root, 'update-ref', $ref, $blob);
    gate-error(phrase('gate.git-could-not-write', ref => $ref, why => $err.trim.lines.head // '')) if $rc != 0;
    $ref;
}

sub json-unescape(Str $s --> Str) {
    $s.subst(/ '\\' (<[nrt"\\/]>) /, { given $0.Str { when 'n' { "\n" }; when 'r' { "\r" }; when 't' { "\t" }; default { $_ } } }, :g)
      .subst(/ '\\u' (<xdigit> ** 4) /, { chr(:16($0.Str)) }, :g);
}

#| Read an approval: from a file when given, else from the ref for this
#| candidate tree.  An empty hash when there is none; a hash with
#| 'malformed' when there is one that cannot be read.
sub load-approval(IO::Path $root, Str $candidate, IO::Path :$file --> Hash) is export {
    my $text;
    with $file {
        return %( malformed => phrase('gate.approval-not-found', file => $file) ) unless $file.f;
        $text = try $file.slurp;
        return %( malformed => phrase('gate.approval-not-text', file => $file) ) without $text;
    }
    else {
        my ($rc, $out, $) = g($root, 'cat-file', '-p', APPROVAL-REFS ~ $candidate);
        return %() if $rc != 0;
        $text = $out;
    }
    return %( malformed => phrase('gate.not-an-approval') )
        unless (json-field($text, 'schema') // '') eq APPROVAL-SCHEMA;
    my %a;
    for <schema repository base candidate proposal_digest approved_by approved_at method note signature> -> $k {
        my $v = json-field($text, $k);
        %a{$k} = json-unescape($v) with $v;
    }
    for <repository base candidate proposal_digest approved_by method> -> $k {
        return %( malformed => phrase('gate.approval-lacks', key => $k) ) unless %a{$k}:exists;
    }
    %a;
}

#| Does this approval cover this proposal, here, now?  Returns a hash:
#| valid, level ('signed' | 'terminal' | 'none'), reasons.  Under
#| :enforce only a signature by an allowed signer counts.
sub validate-approval(%approval, %snap, Str $digest, IO::Path :$approvers, Bool :$enforce = False --> Hash) is export {
    my @why;
    with %approval<malformed> { return %( valid => False, level => 'none', reasons => ($_,).List ) }
    @why.push: phrase('gate.for-another-repository', repo => %approval<repository>.substr(0, SHORT-ID)) if %approval<repository> ne %snap<repository>;
    @why.push: phrase('gate.for-another-base', was => %approval<base>.substr(0, SHORT-ID), now => (%snap<base> // 'none').substr(0, SHORT-ID))
        if %approval<base> ne (%snap<base> // 'none');
    @why.push: phrase('gate.for-another-tree', was => %approval<candidate>.substr(0, SHORT-ID), now => %snap<candidate>.substr(0, SHORT-ID))
        if %approval<candidate> ne %snap<candidate>;
    @why.push: phrase('gate.a-different-proposal') if %approval<proposal_digest> ne $digest;
    return %( valid => False, level => 'none', reasons => @why.List ) if @why;

    return how-a-signed-approval-stands(%approval, :$approvers, :$enforce) if %approval<signature>:exists;
    return %( valid   => False,
              level   => 'none',
              reasons => (phrase('gate.a-terminal-approval-under-enforce', who => %approval<approved_by>),).List )
        if $enforce;
    %( valid => True, level => 'terminal', reasons => () );
}

sub how-a-signed-approval-stands(%approval, IO::Path :$approvers, Bool :$enforce --> Hash) {
    without $approvers {
        return %( valid   => !$enforce,
                  level   => ($enforce ?? 'none' !! 'terminal'),
                  reasons => (phrase('gate.signed-but-not-checked'),).List );
    }
    my $bad = verify-signature(%approval, $approvers);
    return %( valid => False, level => 'none', reasons => ($bad,).List ) if $bad ne '';
    %( valid => True, level => 'signed', reasons => () );
}

# ------------------------------------------------------------------ gate

#| What a change to a promise requires, read from the two trees.
#|
#| What governs a change is what the base declared: each promise says on
#| its card what a change to it requires, and the candidate cannot lower
#| that and use the lower one in the same step.  Changing what an invariant
#| requires is a change a person agrees to like any other, except that
#| requiring more of a promise anyone may edit is free: only lowering
#| costs a yes.  'vibe' and 'solid' are the internal names for exploring
#| and established; they are what the JSON 'protection' map carries.
class Governance {
    has $.base;           # the IZ4 as the base tree has it; the type object where it has none
    has $.candidate;      # the IZ4 as the candidate tree has it

    method !reads($doc --> Bool) { so $doc.defined && $doc.ok }

    #| What a change to this promise requires: 'vibe' or 'solid'.
    method of(Str $id --> Str) {
        return $!base.protection-of($id) if self!reads($!base);
        self!reads($!candidate) ?? $!candidate.protection-of($id) !! 'solid';
    }

    #| The file as a whole: exploring while every invariant of its own is,
    #| else established.
    method of-the-file(--> Str) {
        return ($!base.exploring ?? 'vibe' !! 'solid')      if self!reads($!base);
        return ($!candidate.exploring ?? 'vibe' !! 'solid') if self!reads($!candidate);
        'solid';
    }

    #| Each of the candidate's own invariants and what governs it.
    method of-each(--> Hash) {
        return %() unless self!reads($!candidate);
        %( $!candidate.invariants.grep(*.id.defined).map({ .id => self.of(.id) }) );
    }

    #| What governs one change.  A change to the whole file (its purpose,
    #| its people, its form) follows the file.
    method level-of(%change --> Str) {
        # a base nothing here reads may have promised anything: its candidate cannot lower that by moving to cards
        return 'solid' if $!base.defined and $!base.form eq 'earlier';
        return self.of-the-file unless %change<id>.defined;
        # a promise new to the base is held to what its own card asks: an established one waits for a yes
        my $new-to-the-base = %change<kind> eq 'added' && self!reads($!candidate)
            && !(self!reads($!base) && $!base.invariant(%change<id>).defined);
        return $!candidate.protection-of(%change<id>) if $new-to-the-base;
        self.of(%change<id>);
    }

    #| Whether a change waits for a person's yes.  A promise anyone may edit
    #| waits for nobody; one whose words need a signed yes waits for it.
    #| Removing the file always waits.
    #| Whether a change is to what protects a promise this file names.
    method !changes-a-named-protection(%change --> Bool) {
        return False unless %change<kind> eq 'protection';
        return True if %change<id>.defined;
        %change<before>.defined;
    }

    method waits(%change --> Bool) {
        return True if %change<kind> eq 'removed-file';
        return self!a-change-of-governance-waits(%change)
            if self!changes-a-named-protection(%change);
        self.level-of(%change) eq 'solid';
    }

    #| Lowering what an invariant requires waits where it required a yes;
    #| requiring more of it is free.  For the whole file it follows the file.
    method !a-change-of-governance-waits(%change --> Bool) {
        return True  if %change<lowered>;
        return False if %change<id>.defined;
        self.of-the-file ne 'vibe';
    }

    #| Whether a failing test of this promise holds a commit: where the
    #| promise requires a signed yes in the base or in the candidate.  A
    #| commit that asks more of an invariant is held to what it asks.
    method holds(Str $id --> Bool) {
        so self.of($id) eq 'solid' || (self!reads($!candidate) && $!candidate.protection-of($id) eq 'solid');
    }
}

#| What the gate makes of a change: which parts wait for a yes, which
#| failing tests hold the commit, and which are only reported.  A failing
#| protecting test holds only where the promise's words need a signed yes;
#| elsewhere it is reported.
class Judgement {
    has Governance $.governance is required;
    has      @.changes;
    has      @.protections;
    has      @.checks;
    has      $.skipped = 0;              # linked tests left unrun by --no-checks
    has Bool $.file-is-blocked = False;  # the IZ4 itself needs putting right

    method exploring(--> Bool) { $!governance.of-the-file eq 'vibe' }

    method !asking(--> List) {
        (|@!changes.grep({ .<kind> eq any(@AGREEMENT-KINDS) }),
         |@!protections.grep({ .<kind> eq any(@PROTECTION-AGREEMENT-KINDS) })).List;
    }
    method waiting(--> List) { my $governance = $!governance; self!asking.grep({ $governance.waits($_) }).List }
    method settled(--> List) { my $governance = $!governance; self!asking.grep({ !$governance.waits($_) }).List }

    method !failing(--> List) { @!checks.grep({ .<outcome> eq 'failed' }).List }
    method holding(--> List) { my $governance = $!governance; self!failing.grep({ so .<invariants>.grep({ $governance.holds($_) }) }).List }
    method soft(--> List)    { my $governance = $!governance; self!failing.grep({ !so .<invariants>.grep({ $governance.holds($_) }) }).List }

    #| Checks that could not run, for a promise that is more than exploring.
    method unrun(--> List) {
        my $governance = $!governance;
        @!checks.grep({ .<outcome> eq any(<timeout unassessed>) && so .<invariants>.grep({ $governance.of($_) ne 'vibe' }) }).List;
    }

    method blocks(--> Bool)        { $!file-is-blocked || ?self.holding }
    method wants-a-yes(--> Bool)   { ?self.waiting }
    method is-unassessed(--> Bool) { ?self.unrun || ?$!skipped }

    method outcome(Bool :$agreed = False --> Str) {
        return 'blocked'            if self.blocks;
        return 'agreement-required' if self.wants-a-yes and not $agreed;
        return 'unassessed'         if self.is-unassessed;
        'pass';
    }

    #| What was noticed and holds nobody, as the result carries it: 'vibe'
    #| while the whole file is exploring, 'settling' where only some of it is.
    method noticed() {
        my %counts = changes => self.settled.elems, failing => self.soft.elems;
        return (vibe => %counts) if self.exploring;
        return (settling => %counts) if self.soft or self.settled;
        Nil;
    }

    method notes(--> List) {
        my @soft    = self.soft;
        my $skipped = $!skipped;
        my @notes;
        @notes.push: failing-while-exploring(@soft.map(*<file>)) if @soft and not self.exploring;
        @notes.push: checks-not-run($skipped) if $skipped;
        @notes.List;
    }
}

#| The whole gate: snapshots, the two diffs, the checks, the approval,
#| the outcome.  Returns the iz4-gate/1 result as a hash; an operational
#| error is an exception the caller turns into that outcome.
sub run-gate(IO::Path $root, Bool :$staged = False, Str :$base, Str :$candidate, Bool :$enforce = False,
             Bool :$checks = True, Int :$timeout = CHECK-TIMEOUT, Str :$check-cmd, IO::Path :$approval-file, IO::Path :$approvers,
             :&progress --> Hash) is export {
    my %snap = snapshots($root, :$staged, :$base, :$candidate);
    my $base-src = %snap<base>.defined ?? tree-file($root, %snap<base>, ROOT-NAME) !! Str;
    my $cand-src = tree-file($root, %snap<candidate>, ROOT-NAME);
    my $base-doc = $base-src.defined ?? IZ4::Intent::Document.parse($base-src) !! IZ4::Intent::Document;
    my $cand-doc = $cand-src.defined ?? IZ4::Intent::Document.parse($cand-src) !! IZ4::Intent::Document;
    my %r = the-result-begins(%snap, $base-doc, $cand-doc, :$enforce);
    return nothing-is-committed-to-here(%r, %snap, $root) if not $cand-doc.defined and not $base-doc.defined;

    my $governance  = Governance.new(:base($base-doc), :candidate($cand-doc));
    my @changes     = |commitment-changes($base-doc, $cand-doc, :base-source($base-src // '')), |governance-changes($base-doc, $cand-doc);
    my %shown       = what-the-trees-show($root, %snap, $base-doc, $cand-doc, :$checks, :$timeout, :$check-cmd, :&progress);
    my @protections = |%shown<protections>;
    my @checks      = |%shown<checks>;
    my %p           = proposal(%snap, @changes, @protections);
    my $digest      = proposal-digest(%p);
    my $judged      = Judgement.new(:$governance, :@changes, :@protections, :@checks, :skipped(%shown<skipped>), :file-is-blocked(is-blocked(%p)));

    %r<changes>           = @changes.List;
    %r<protections>       = @protections.List;
    %r<checks>            = @checks.List;
    %r<touches>           = %shown<touches>.List;
    %r<proposal_digest>   = $digest;
    %r<environment_links> = %shown<linked>;
    %r<intent_mode>       = $judged.exploring ?? 'exploring' !! 'established';
    %r<protection>        = $governance.of-each;
    %r{.key} = .value with $judged.noticed;

    my %approval = load-approval($root, %snap<candidate>, :file($approval-file));
    %r<approval> = how-the-approval-stands(%approval, %snap, $digest, :asked($judged.wants-a-yes), :blocked($judged.blocks), :$approvers, :$enforce);
    my $outcome  = $judged.outcome(:agreed(%r<approval><status> eq 'valid'));
    %r<outcome>   = $outcome;
    # the proposal in plain words, for a person who is not reading JSON: a web page shows these lines
    %r<words>     = proposal-lines(%( changes => %r<changes>, protections => %r<protections> )).Array;
    %r<exit_code> = $enforce ?? %EXIT-CODE{$outcome} !! 0;
    # what the staged tree leaves out: an IZ4 or a protecting test that is
    # edited but not staged was not judged.  Said on a pass, where silence
    # would read as "nothing changed"; a hold already has its own next step.
    %r<unstaged>  = %snap<selection> eq 'staged' ?? unstaged-of($root, (ROOT-NAME, |@checks.map(*.<file>))) !! ();
    my @next = next-steps-for($outcome, %snap, @changes, @checks, :$checks);
    @next.push: "git add {%r<unstaged>.join(' ')}" if %r<unstaged> && $outcome eq 'pass';
    %r<notes> = $judged.notes;
    %r<next>  = @next.List;
    %r;
}

sub the-result-begins(%snap, $base-doc, $cand-doc, Bool :$enforce --> Hash) {
    my %iz4 = base_present => $base-doc.defined, candidate_present => $cand-doc.defined;
    with $cand-doc // $base-doc { %iz4<form> = .form }      # the candidate's form, else the base's
    %(
        schema        => GATE-SCHEMA,
        tool          => "iz4/{VERSION}",
        mode          => ($enforce ?? 'enforce' !! 'advisory'),
        repository    => %snap<repository>,
        selection     => %snap<selection>,
        base          => %snap<base> // 'none',
        base_ref      => %snap<base_ref>,
        candidate     => %snap<candidate>,
        candidate_ref => %snap<candidate_ref>,
        iz4           => %iz4,
    );
}

sub nothing-is-committed-to-here(%r, %snap, IO::Path $root --> Hash) {
    %r<changes>         = ();
    %r<protections>     = ();
    %r<checks>          = ();
    %r<touches>         = ();
    %r<proposal_digest> = '';
    %r<approval>        = %( status => 'not-needed' );
    %r<outcome>         = 'pass';
    %r<notes>           = (phrase('gate.nothing-commits-here'),).List;
    %r<exit_code>       = 0;
    %r<unstaged>        = %snap<selection> eq 'staged' ?? unstaged-of($root, (ROOT-NAME,)) !! ();
    %r<next>            = %r<unstaged> ?? ("git add {%r<unstaged>.join(' ')}",).List !! ();
    %r;
}

#| One promise's governance, raised or lowered, by the words on its card.
sub governance-changes($base-doc, $cand-doc --> List) {
    return () unless $base-doc.defined;
    return () unless $cand-doc.defined;
    return () unless $base-doc.ok;
    return () unless $cand-doc.ok;
    my @changes;
    for $cand-doc.invariants.grep(*.id.defined) -> $inv {
        my $old = $base-doc.invariant($inv.id) // next;
        next if ($old.change // '') eq ($inv.change // '');
        my $lower = $base-doc.protection-of($inv.id) eq 'solid' && $cand-doc.protection-of($inv.id) eq 'vibe';
        @changes.push: %(
            kind    => 'protection',
            id      => $inv.id,
            before  => ($old.change // '(none)'),
            after   => ($inv.change // '(none)'),
            lowered => $lower,
            detail  => ($lower ?? phrase('gate.asks-less') !! phrase('gate.asks-more')),
        );
    }
    @changes.List;
}

#| What the two trees show once written out: which protecting tests
#| changed, how the linked tests ran, and which invariants the change
#| touches by their own words.
#|
#| First only the test files of each tree: enough to see which invariants
#| have a test naming them and what happened to those tests.  The whole
#| candidate tree is written out only when there is a check to run in it.
sub what-the-trees-show(IO::Path $root, %snap, $base-doc, $cand-doc, Bool :$checks, Int :$timeout, Str :$check-cmd, :&progress --> Hash) {
    my ($base-dir, $cand-dir);
    LEAVE { rm-tree($_) with $base-dir; rm-tree($_) with $cand-dir }

    $cand-dir = export-tree($root, %snap<candidate>, :tests-only);
    my @protections;
    if %snap<base>.defined and both-are-read($base-doc, $cand-doc) {
        $base-dir    = export-tree($root, %snap<base>, :tests-only);
        @protections = protection-changes($base-doc, $base-dir, $cand-doc, $cand-dir);
    }
    my $named = $cand-doc.defined && $cand-doc.ok
        ?? +evidence-for($cand-doc, $cand-dir)<state>.values.grep(* eq 'named') !! 0;
    my @checks;
    my $linked = 0;
    if $checks and $named {
        rm-tree($cand-dir);
        $cand-dir = export-tree($root, %snap<candidate>);
        $linked   = link-environment($root, $cand-dir);
        @checks   = run-checks($cand-doc, $cand-dir, :$timeout, :cmd($check-cmd), :jobs(check-jobs(:$root)), :&progress);
    }
    %(
        protections => @protections,
        checks      => @checks,
        linked      => $linked,
        # --no-checks: how many linked tests went unrun, so that skipping
        # nothing is a pass and skipping something is never one
        skipped     => ($checks ?? 0 !! $named),
        touches     => touched-by-the-change($root, %snap, $cand-doc),
    );
}

#| Whether both sides of a change could be read.
sub both-are-read($base-doc, $cand-doc --> Bool) {
    return False without $base-doc;
    $cand-doc.defined;
}

sub touched-by-the-change(IO::Path $root, %snap, $cand-doc --> List) {
    return () without %snap<base>;
    return () without $cand-doc;
    my ($rc, $diff, $) = g($root, 'diff', '--no-color', %snap<base>, %snap<candidate>);
    return () unless $rc == 0;
    touched-invariants($cand-doc, $diff).map({ %( id => .<id>, terms => .<terms>.List ) }).List;
}

#| Where the approval for this change stands: not needed, missing, or
#| checked against this exact proposal.
sub how-the-approval-stands(%approval, %snap, Str $digest, Bool :$asked, Bool :$blocked, IO::Path :$approvers, Bool :$enforce --> Hash) {
    return %( status => ($blocked ?? 'not-applicable' !! 'not-needed') ) unless $asked;
    return %( status => ($blocked ?? 'not-applicable' !! 'not-needed') ) if $blocked;
    return %( status => 'missing', level => 'none', reasons => (phrase('gate.no-approval-for-this'),).List ) unless %approval;
    my %verdict = validate-approval(%approval, %snap, $digest, :$approvers, :$enforce);
    %(
        status      => (%verdict<valid> ?? 'valid' !! 'invalid'),
        level       => %verdict<level>,
        approved_by => %approval<approved_by> // '',
        approved_at => %approval<approved_at> // '',
        method      => %approval<method> // '',
        reasons     => %verdict<reasons>,
    );
}

sub next-steps-for(Str $outcome, %snap, @changes, @checks, Bool :$checks --> List) {
    given $outcome {
        when 'blocked'            { steps-that-unblock(@changes, @checks) }
        when 'agreement-required' { (the-approve-command(%snap),) }
        when 'unassessed'         { steps-that-let-the-checks-run(@checks, :$checks) }
        default                   { () }
    }
}

sub steps-that-unblock(@changes, @checks --> List) {
    my sub changed(Str $kind) { so @changes.grep({ .<kind> eq $kind }) }
    my @next;
    @next.push: 'iz4 foundation restore' if changed('foundation');
    @next.push: 'iz4 check' if changed('invalid');
    @next.push: phrase('gate.a-name-never-used')  if changed('reused-name');
    @next.push: phrase('gate.keep-the-card-form') if changed('format-regressed');
    # a failing test is never a reason to send anyone to approve: the promise stands as written until a person changes it
    @next.push: make-the-test-pass(.<file>, .<invariants>) for @checks.grep({ .<outcome> eq 'failed' }).head(1);
    @next.List;
}

#| One command, and nothing to look up: approve finds the change, the key
#| and where to send it.
sub the-approve-command(%snap --> Str) {
    return 'iz4 approve' if %snap<selection> eq 'staged';
    "iz4 approve --candidate={%snap<candidate_ref>}" ~ (%snap<base_ref> eq 'none' ?? ' --base=none' !! "");
}

sub steps-that-let-the-checks-run(@checks, Bool :$checks --> List) {
    my @next = @checks.grep({ .<outcome> eq any(<timeout unassessed>) }).map({ how-to-let-it-run($_) });
    @next.push: phrase('gate.run-with-checks') unless $checks;
    @next.List;
}

sub how-to-let-it-run(%check --> Str) {
    return phrase('gate.run-it-yourself', file => %check<file>)          if %check<outcome> eq 'timeout';
    return phrase('gate.install-its-dependencies', file => %check<file>) if %check<detail>.starts-with(phrase('gate.could-not-run-it'));
    phrase('gate.set-the-check-command', file => %check<file>);
}

# ------------------------------------------------------------------ hook

constant GATE-HOOK-MARK is export = '# iz4 gate hook';

#| What an enforcing hook runs.  When the gate needs agreement, or an
#| invariant no longer holds, and a person
#| is committing at a terminal, it asks them there and then and goes on
#| with the commit: no command to remember.  Anything else committing (a
#| script, an agent: no terminal on standard error) is refused as before.
constant GATE-HOOK-ENFORCE is export = q:to/END/.chomp;
    iz4 gate --staged --enforce --brief --ask && exit 0
    rc=$?
    { [ "$rc" = 2 ] || [ "$rc" = 3 ]; } && [ -t 2 ] && [ -r /dev/tty ] || exit $rc
    iz4 approve </dev/tty || exit $rc
    exec iz4 gate --staged --enforce --brief
    END

#| The pre-commit hook: the gate on the staged tree.  Advisory unless
#| written with :enforce.
sub gate-hook-text(Bool :$enforce = False --> Str) is export {
    qq:to/END/;
    #!/bin/sh
    {GATE-HOOK-MARK} (written by 'iz4 gate install'; delete this file to remove it)
    command -v iz4 >/dev/null 2>&1 || exit 0
    {$enforce ?? GATE-HOOK-ENFORCE !! 'iz4 gate --staged --brief; exit 0'}
    END
}

#| The pre-commit hook Git runs here when it is a shared one (core.hooksPath)
#| that runs the enforcing gate only where a repository has opted in
#| ('git config iz4.gate enforce'); the type object when there is none.
sub shared-gate-hook(IO::Path $iz4 --> IO::Path) is export {
    my ($hrc, $hpath, $) = git($iz4, 'config', '--get', 'core.hooksPath');
    return IO::Path unless $hrc == 0;
    return IO::Path if $hpath.trim eq '';
    my ($rc, $out, $) = git($iz4, 'rev-parse', '--git-path', 'hooks/pre-commit');
    return IO::Path if $rc != 0;
    my $file = $out.trim.IO;
    $file = $iz4.parent.add($file) unless $file.is-absolute;
    return IO::Path unless $file.f;
    return IO::Path unless $file.x;
    my $text = (try $file.slurp) // '';
    return IO::Path unless $text.contains('--get iz4.gate');
    my @holds = $text.lines.grep({ !.trim.starts-with('#') && .contains('iz4 gate') && .contains('--enforce') });
    @holds ?? $file !! IO::Path;
}

#| Puts the gate on commits here, and says what it did.  Where the machine
#| keeps a shared hook that waits for a repository to opt in, opting in is
#| the whole of it: iz4 writes nothing into a shared hooks directory, and
#| the setting lives in this repository's own .git/config.  That hook only
#| holds, so an advisory install has nothing to install there, and says so.
#| Anywhere else it writes .git/hooks/pre-commit.
sub install-gate-hook(IO::Path $iz4, Bool :$enforce = False, Bool :$force = False --> Str) is export {
    my $shared = shared-gate-hook($iz4);
    if $shared.defined {
        X::IZ4.new(message => the-shared-hook-only-holds($shared)).throw unless $enforce;
        my ($rc, $out, $) = git($iz4, 'config', '--local', '--get', 'iz4.gate');
        return 'unchanged' if $rc == 0 and $out.trim eq 'enforce';
        my ($src, $, $serr) = git($iz4, 'config', '--local', 'iz4.gate', 'enforce');
        X::IZ4.new(message => phrase('gate.could-not-opt-in', shared => $shared, why => $serr.trim)).throw if $src != 0;
        return phrase('gate.on-through-the-shared-hook', shared => $shared);
    }
    install-hook($iz4, :$force, :hook<pre-commit>, :text(gate-hook-text(:$enforce)),
                 :mark(GATE-HOOK-MARK), :manual('iz4 gate --staged'));
}

#| What checks a commit here, read from the hook Git would run (it follows
#| core.hooksPath): 'enforce' when it runs the enforcing gate, 'advisory'
#| when it runs the gate and holds nothing, 'none' when no hook runs the
#| gate, '' outside a Git repository.  A hook that acts only where the
#| repository opted in ('git config iz4.gate enforce') counts only there.
#| A file fact: that the hook exists, never that every commit went through it.
sub commit-hook-state(IO::Path $root --> Str) is export {
    my $at = $root.add('IZ4');
    my ($rc, $out, $) = git($at, 'rev-parse', '--git-path', 'hooks/pre-commit');
    return '' if $rc != 0;
    my $file = $out.trim.IO;
    $file = $root.add($file) unless $file.is-absolute;
    return 'none' unless $file.f;
    return 'none' unless $file.x;
    my $text = (try $file.slurp) // '';
    my @calls = $text.lines.grep({ !.trim.starts-with('#') && .contains('iz4 gate') });
    return 'none' unless @calls;
    if $text.contains('--get iz4.gate') {
        my ($crc, $cout, $) = git($at, 'config', '--local', '--get', 'iz4.gate');
        return 'none' unless $crc == 0;
        return 'none' unless $cout.trim eq 'enforce';
    }
    @calls.grep(*.contains('--enforce')) ?? 'enforce' !! 'advisory';
}
