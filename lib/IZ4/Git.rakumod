# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Git;

use IZ4::Core::Words;
use IZ4::Words;

#| Run git in the directory of $file.  Returns (exit-code, stdout, stderr).
#| If git cannot be run at all, exit-code is 127 and stderr explains why.
sub git(IO::Path $file, *@args) is export {
    my $proc = try run 'git', '-C', $file.parent.Str, |@args, :out, :err;
    without $proc {
        return 127, '', phrase('core.git-cannot-run');
    }
    my $out = $proc.out.slurp(:close);
    my $err = $proc.err.slurp(:close);
    return $proc.exitcode, $out, $err;
}

#| True when $file is tracked by a Git repository.
sub git-tracked(IO::Path $file --> Bool) is export {
    my ($rc, $, $) = git($file, 'ls-files', '--error-unmatch', '--', $file.basename);
    $rc == 0;
}

#| Concise history of $file, or Nil when there is none.
sub git-log(IO::Path $file --> Str) is export {
    return Nil unless git-tracked($file);
    my ($rc, $out, $) = git($file, 'log', '--date=short',
        '--format=%ad  %h  %s', '--follow', '--', $file.basename);
    return Nil if $rc != 0 or $out.trim eq '';
    $out;
}

#| Diff for $file via Git.  With no revisions, compares the working tree
#| with the last commit (or the index when there is no commit yet).
#| Returns (exit-code, stdout, stderr); exit-code 127 means no Git.
sub git-diff(IO::Path $file, *@revs) is export {
    return 127, '', phrase('core.no-history-for', name => $file.basename) unless git-tracked($file);
    my @spec = @revs;
    if not @spec {
        my ($rc, $, $) = git($file, 'rev-parse', '--verify', '--quiet', 'HEAD');
        @spec = 'HEAD' if $rc == 0;
    }
    git($file, 'diff', '--no-color', |@spec, '--', $file.basename);
}
