# The machine interface: what an environment driver calls.  iz4 knows no
# harness; a driver (321, a native hook, a Git hook, CI) knows its
# environment and calls these.
unit module IZ4::Command::Machine;

use IZ4;
use IZ4::Document;
use IZ4::Register;
use IZ4::Git;
use IZ4::Machine;
use IZ4::CLI::Talk;
use IZ4::CLI::Repository;
use IZ4::CLI::Unseen;

sub discover-command(Bool :$json = False, Str :$dir) is export {
    my %d = discover($dir.defined ?? $dir.IO !! $*CWD);
    if $json { say json-encode(%d) }
    elsif !%d<present> { say 'no IZ4 governs this directory' }
    else {
        say "IZ4: {%d<file>}";
        say "sha256: {%d<sha256>}";
        say %d<valid> ?? 'valid' !! "invalid: {%d<errors>.join('; ')}";
        say "invariants ({%d<format>}): {%d<invariants>.map(*<id>).join(', ')}";
    }
    0;
}

#| The questions that help a person write an invariant, as data, so a page
#| that is not a terminal can ask them.
sub draft-questions-command(--> Int) is export { say json-encode(draft-questions()); 0 }

#| Questions about a draft, as data.  With a name and a file, also whether
#| the name can be used there, and the digest the promise would have.
sub draft-check-command(Str :$when = '', Str :$always = '', Str :$protects = '', Str :$name, Str :$file) is export {
    my $rule = $always;
    my %r = draft-check(:reach($when), :$rule, :because($protects));
    with $name {
        my $path = resolve-target($file);
        my $doc = check-doc($path);
        my $id = clauses-identity($name, $doc.domain // 'example.com');
        %r<identity> = $id;
        try {
            check-new-name($path, $doc, $id);
            CATCH { when X::IZ4 { %r<findings>.push: %( clause => 'NAME', code => 'name', level => 'ask', message => .message ); %r<ok> = False } }
        }
        %r<digest> = sha256-text(canonical-card($id, $when.trim, ($rule.trim,), ($protects.trim,)))
            if $rule.trim ne '' && $when.trim ne '';
    }
    say json-encode(%r);
    0;
}

sub context-command(Bool :$json = False, Str :$file) is export {
    my %c = context(resolve-target($file));
    print $json ?? json-encode(%c) ~ "\n" !! %c<text>;
    0;
}

sub say-check(%r, Bool $json --> Int) {
    if $json { say json-encode(%r) } else { .say for check-lines(%r) }
    %r<exit_code>;
}

sub check-action-command(Bool :$json = False, Str :$action, Str :$dir) is export {
    my $text = $action // $*IN.slurp;
    my $parsed = try Rakudo::Internals::JSON.from-json($text);
    user-error('check action reads one JSON object describing the action: operation, target, and optionally parameters, resource, repository, recipient, context')
        unless $parsed ~~ Associative;
    say-check(check-action(%$parsed, :dir($dir.defined ?? $dir.IO !! $*CWD)), $json);
}

sub change-options(Bool :$staged, Bool :$worktree, Str :$base, Str :$candidate, Bool :$checks, Int :$timeout, Str :$check-cmd,
                   Str :$approval, Str :$approvers --> Hash) {
    user-error('choose one of --worktree, --staged or --candidate=REV') if ($worktree, $staged, $candidate.defined).grep(?*).elems > 1;
    # the command that runs one linked test: the flag or IZ4_CHECK_CMD, else this
    # repository's own 'git config iz4.checkCmd', exactly as the gate reads it
    my $cmd = $check-cmd // do {
        my $root = try gate-root(Str);
        my ($rc, $out, $) = $root.defined ?? git($root.add(ROOT-NAME), 'config', '--get', 'iz4.checkCmd') !! (1, '', '');
        $rc == 0 && $out.trim ne '' ?? $out.trim !! Str;
    };
    %( staged => $staged, worktree => $worktree, base => $base, candidate => $candidate, checks => $checks, timeout => $timeout,
       check-cmd => $cmd, approval-file => ($approval.defined ?? $approval.IO !! IO::Path),
       approvers => ($approvers.defined ?? $approvers.IO !! IO::Path) );
}

sub check-change-command(Bool :$staged = False, Bool :$worktree = False, Str :$base, Str :$candidate, Bool :$json = False,
                         Bool :$checks = True, Int :$timeout = 300, Str :$check-cmd = %*ENV<IZ4_CHECK_CMD> // Str,
                         Str :$approval, Str :$approvers = %*ENV<IZ4_APPROVERS> // Str, Str :$file) is export {
    my %o = change-options(:$staged, :$worktree, :$base, :$candidate, :$checks, :$timeout, :$check-cmd, :$approval, :$approvers);
    say-check(check-change(gate-root($file), |%o), $json);
}

sub verify-command(Bool :$staged = False, Bool :$worktree = False, Str :$base, Str :$candidate, Str :$summary,
                   Bool :$json = False, Bool :$checks = True, Int :$timeout = 300, Str :$check-cmd = %*ENV<IZ4_CHECK_CMD> // Str,
                   Str :$approval, Str :$approvers = %*ENV<IZ4_APPROVERS> // Str, Str :$file) is export {
    my %o = change-options(:$staged, :$worktree, :$base, :$candidate, :$checks, :$timeout, :$check-cmd, :$approval, :$approvers);
    my $root = gate-root($file);
    my %v = verify($root, :$summary, |%o);
    with %v<evidence><gate> -> %g {
        note-unseen($root, $_) for @(%g<settled> // []).grep(*.<approval> eq 'not-needed');
        note-unseen($root, %g);
    }
    record-last($root, %v);
    say-check(%v, $json);
}

#| Keep what the last verify said, beside the checks record, for any reader
#| that shows it between turns (a status line, a mission control screen):
#| iz4's own words, so no driver rewrites them.  A record that cannot be
#| written never changes the result.
sub record-last(IO::Path $root, %v) {
    my $f = (checks-record($root) // return).parent.add('last.json');
    my $mark = %( pass => '◈', warn => '!', block => '◇', needs_human => '?' ){%v<result>} // '?';
    try {
        $f.parent.mkdir;
        $f.spurt(json-encode(%( schema => 'iz4-last/1', at => DateTime.now.utc.truncated-to('second').Str, tool => %v<tool>,
                                 check => 'verify', result => %v<result>, reason => %v<reason>, mark => $mark,
                                 line => "$mark IZ4: %v<reason>", unseen => +unseen-of($root)<items>.keys,
                                 tree => ((%v<evidence><gate> // {})<candidate> // '') )) ~ "\n");
    }
}
