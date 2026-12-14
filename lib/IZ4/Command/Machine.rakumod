# The machine interface: what an environment driver calls.  iz4 knows no
# harness; a driver (321, a native hook, a Git hook, CI) knows its
# environment and calls these.
unit module IZ4::Command::Machine;

use IZ4::Settings;
use IZ4;
use IZ4::Document;
use IZ4::Register;
use IZ4::Machine;
use IZ4::CLI::Talk;
use IZ4::CLI::Repository;
use IZ4::CLI::Unseen;

sub print-as-json(%document --> Int) {
    say json-encode(%document);
    0;
}

sub discover-command(Bool :$json = False, Str :$dir) is export {
    my %found = discover($dir.defined ?? $dir.IO !! $*CWD);
    return print-as-json(%found) if $json;
    unless %found<present> {
        say 'no IZ4 governs this directory';
        return 0;
    }
    say "IZ4: {%found<file>}";
    say "sha256: {%found<sha256>}";
    say %found<valid> ?? 'valid' !! "invalid: {%found<errors>.join('; ')}";
    say "invariants ({%found<format>}): {%found<invariants>.map(*<id>).join(', ')}";
    0;
}

sub context-command(Bool :$json = False, Str :$file) is export {
    my %context = context(resolve-target($file));
    print $json ?? json-encode(%context) ~ "\n" !! %context<text>;
    0;
}

# ------------------------------------------------------------ drafting, for a page

#| The questions that help a person write an invariant, as data, so a page
#| that is not a terminal can ask them.
sub draft-questions-command(--> Int) is export { print-as-json(draft-questions()) }

#| Questions about a draft, as data.  With a name and a file, also whether
#| the name can be used there, and the digest the promise would have.
sub draft-check-command(Str :$when = '', Str :$always = '', Str :$protects = '', Str :$name, Str :$file) is export {
    my %result = draft-check(:reach($when), :rule($always), :because($protects));
    add-what-the-name-settles(%result, $name, resolve-target($file), :$when, :$always, :$protects) if $name.defined;
    print-as-json(%result);
}

sub add-what-the-name-settles(%result, Str $name, IO::Path $path, Str :$when!, Str :$always!, Str :$protects!) {
    my $doc = check-doc($path);
    my $id  = clauses-identity($name, $doc.domain // 'example.com');
    %result<identity> = $id;
    with why-the-name-cannot-be-used($path, $doc, $id) {
        %result<findings>.push: %( clause => 'NAME', code => 'name', level => 'ask', message => $_ );
        %result<ok> = False;
    }
    %result<digest> = sha256-text(canonical-card($id, $when.trim, ($always.trim,), ($protects.trim,)))
        if $always.trim ne '' && $when.trim ne '';
}

#| Nothing when the name is free to use; else the reason, in iz4's words.
sub why-the-name-cannot-be-used(IO::Path $path, IZ4::Document $doc, Str $id --> Str) {
    my $why = Str;
    try {
        check-new-name($path, $doc, $id);
        CATCH { when X::IZ4 { $why = .message } }
    }
    $why;
}

# ------------------------------------------------------------ the checks a driver puts work to

#| A check's answer: the document for a program, else its lines; the exit
#| code is the check's own.
sub say-check(%result, Bool $json --> Int) {
    if $json { say json-encode(%result) } else { .say for check-lines(%result) }
    %result<exit_code>;
}

sub check-action-command(Bool :$json = False, Str :$action, Str :$dir) is export {
    my $described = try Rakudo::Internals::JSON.from-json($action // $*IN.slurp);
    user-error('check action reads one JSON object describing the action: operation, target, and optionally parameters, resource, repository, recipient, context')
        unless $described ~~ Associative;
    say-check(check-action(%$described, :dir($dir.defined ?? $dir.IO !! $*CWD)), $json);
}

sub check-change-command(Bool :$staged = False, Bool :$worktree = False, Str :$base, Str :$candidate, Bool :$json = False,
                         Bool :$checks = True, Int :$timeout = CHECK-TIMEOUT, Str :$check-cmd = %*ENV<IZ4_CHECK_CMD> // Str,
                         Str :$approval, Str :$approvers = %*ENV<IZ4_APPROVERS> // Str, Str :$file) is export {
    my %which = change-options(:$staged, :$worktree, :$base, :$candidate, :$checks, :$timeout, :$check-cmd, :$approval, :$approvers);
    say-check(check-change(gate-root($file), |%which), $json);
}

sub verify-command(Bool :$staged = False, Bool :$worktree = False, Str :$base, Str :$candidate, Str :$summary,
                   Bool :$json = False, Bool :$checks = True, Int :$timeout = CHECK-TIMEOUT, Str :$check-cmd = %*ENV<IZ4_CHECK_CMD> // Str,
                   Str :$approval, Str :$approvers = %*ENV<IZ4_APPROVERS> // Str, Str :$file) is export {
    my %which = change-options(:$staged, :$worktree, :$base, :$candidate, :$checks, :$timeout, :$check-cmd, :$approval, :$approvers);
    my $root = gate-root($file);
    my %verdict = verify($root, :$summary, |%which);
    with %verdict<evidence><gate> -> %gate {
        note-unseen($root, $_) for @(%gate<settled> // []).grep(*.<approval> eq 'not-needed');
        note-unseen($root, %gate);
    }
    record-last($root, %verdict);
    say-check(%verdict, $json);
}

#| Which change to look at and how, as check-change and verify take it.
sub change-options(Bool :$staged, Bool :$worktree, Str :$base, Str :$candidate, Bool :$checks, Int :$timeout, Str :$check-cmd,
                   Str :$approval, Str :$approvers --> Hash) {
    user-error('choose one of --worktree, --staged or --candidate=REV') if ($worktree, $staged, $candidate.defined).grep(?*).elems > 1;
    %( staged        => $staged,
       worktree      => $worktree,
       base          => $base,
       candidate     => $candidate,
       checks        => $checks,
       timeout       => $timeout,
       check-cmd     => the-check-command($check-cmd),
       approval-file => ($approval.defined ?? $approval.IO !! IO::Path),
       approvers     => ($approvers.defined ?? $approvers.IO !! IO::Path) );
}

#| The command that runs one linked test: the flag or IZ4_CHECK_CMD, else
#| this repository's own setting, exactly as the gate reads it.
sub the-check-command(Str $given --> Str) {
    return $given with $given;
    my $root = try gate-root(Str);
    $root.defined ?? check-command-for($root.add(ROOT-NAME), Str) !! Str;
}

#| Keep what the last verify said, beside the checks record, for any reader
#| that shows it between turns (a status line, a mission control screen):
#| iz4's own words, so no driver rewrites them.  A record that cannot be
#| written never changes the result.
sub record-last(IO::Path $root, %verdict) {
    my $beside = checks-record($root) // return;
    my $file   = $beside.parent.add('last.json');
    my $mark   = %( pass => '◈', warn => '!', block => '◇', needs_human => '?' ){%verdict<result>} // '?';
    try {
        $file.parent.mkdir;
        $file.spurt(json-encode(%( schema => 'iz4-last/1',
                                   at     => DateTime.now.utc.truncated-to('second').Str,
                                   tool   => %verdict<tool>,
                                   check  => 'verify',
                                   result => %verdict<result>,
                                   reason => %verdict<reason>,
                                   mark   => $mark,
                                   line   => "$mark IZ4: {%verdict<reason>}",
                                   unseen => +unseen-of($root)<items>.keys,
                                   tree   => ((%verdict<evidence><gate> // {})<candidate> // '') )) ~ "\n");
    }
}
