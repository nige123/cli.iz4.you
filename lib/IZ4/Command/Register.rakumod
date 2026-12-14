# iz4 register, report and badge: the commands that reach the register.
unit module IZ4::Command::Register;

use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::Help;
use IZ4::CLI::Talk;

sub register-command(Str :$url, Str :$token, Str :$file,
                     Bool :$github = False, Bool :$force = False) is export {
    my $path = resolve-target($file);
    my $name = display-name($path);
    head('register', 'connect this IZ4 to iz4.you');
    with $url {
        my $f = save-register-url($path, $url);
        say "Register URL saved to {display-name($f)}";
    }
    with $token {
        my $u = register-url($path)
            // user-error("save the reports URL first: iz4 register --url=<reports URL>");
        save-token($u, $token);
        say "Token saved to {token-store()} - outside the repository; do not commit it.";
    }
    if $github {
        my $u = register-url($path)
            // user-error("save the reports URL first: iz4 register --url=<reports URL> --github");
        say install-github-workflow($path, :$force) eq 'unchanged'
            ?? '.github/workflows/iz4.yml is already set up'
            !! 'Wrote .github/workflows/iz4.yml: every push installs iz4 (runtime cached) and runs iz4 report';
        my $t = $token // token-for($u);
        if $t.defined {
            given set-github-secret($path, $t) {
                when 'set'   { say 'Stored the token as the repository secret S2R_TOKEN (GitHub CLI).' }
                when 'no-gh' { say 'No GitHub CLI found. Add a repository secret named S2R_TOKEN with your token (Settings > Secrets and variables > Actions).' }
                default      { user-error("the GitHub CLI could not set the secret ($_). Sign in with: gh auth login, then run: iz4 register --github") }
            }
            say "Next: commit and push {display-name(register-file($path))} and .github/workflows/iz4.yml; every push then reports.";
        }
        else {
            say 'No reporting token yet. Mint one on the Connect CI page, then: iz4 register --token=<token> --github';
        }
    }
    my $rc = 0;
    if !$url.defined && !$token.defined && !$github {
        with register-url($path) -> $u {
            say "$name reports to $u";
            with token-for($u) -> $t {
                $rc = record-checkpoint($path, $u, $t);
            }
            else {
                say "No reporting token yet. Mint one on the project's Connect CI page, then:\n  iz4 register --token=<token>";
            }
        }
        else {
            print qq:to/END/;
            $name is not connected to a register yet.

            To make it discoverable on the IZ4 register:
              1. Sign up first (email passcode): {REGISTER-START}
              2. Create a project there and mint a reporting token (shown once)
              3. Connect this IZ4 (add --github to set up GitHub Actions too):
                   iz4 register --url=<the project's reports URL> --token=<the token>
              4. Submit evidence: iz4 report
              5. Publish the card on iz4.you, then record a checkpoint: iz4 register

            A report carries presence, digest, counts and check outcomes -
            never the text of your IZ4. Only register and report, and the
            agent behind suggest, reach the network; every other iz4
            command stays offline.
            END
        }
    }
    say '';
    say trademark-licence-note();
    $rc;
}

#| A connected 'iz4 register' records a registration checkpoint: this exact
#| declaration, at this revision, mattered now. Evidence for HEAD goes
#| first, so the register has something to bind; then the checkpoint, which
#| the register chains to its predecessor. Every report is evidence for one
#| revision; only this is a registration. Returns the exit code.
sub record-checkpoint(IO::Path $path, Str $url, Str $token --> Int) {
    my ($dirty, $, $) = git($path, 'diff', '--quiet', 'HEAD', '--', $path.basename);
    if $dirty == 1 {
        note "{display-name($path)} has uncommitted changes. A checkpoint records the committed declaration, so commit it first, then: iz4 register";
        return 1;
    }
    my %report = collect-report($path);
    my $rev    = %report<revision>.substr(0, 12);
    my ($code, $reply) = submit-report($url, $token, json-encode(%report));
    unless 200 <= $code < 300 {
        note $code == 0
            ?? "register unreachable: $reply"
            !! "register answered $code to the report: {$reply.substr(0, 300)}";
        note 'No checkpoint recorded: the register needs evidence for this revision first.';
        return 1;
    }
    say "submitted {%report<report_id>} ({display-name($path)} at $rev)";

    ($code, $reply) = submit-checkpoint(registrations-url($url), $token, checkpoint-body(%report));
    my $seq  = json-field($reply, 'sequence');
    my $card = json-field($reply, 'card');
    if $code == 201 {
        my $pred = json-field($reply, 'predecessor');
        say "Registered declaration: checkpoint $seq (revision $rev"
            ~ ($pred.defined ?? ", follows checkpoint $pred)" !! ", the first)");
        say "card: $card" with $card;
        return 0;
    }
    if $code == 200 {
        say "Registered declaration: checkpoint $seq already records this declaration; nothing new to record.";
        say "card: $card" with $card;
        return 0;
    }
    if $code == 0 {
        note "register unreachable: $reply";
        note 'No checkpoint recorded. The report went through; run iz4 register again when the register is reachable.';
        return 1;
    }
    my $error = json-field($reply, 'error') // '';
    my $msg   = json-field($reply, 'message') // $reply.substr(0, 300);
    note "register answered $code: $msg";
    note do given $error {
        when 'not_registered'  { "No checkpoint recorded. Publish the project's card on iz4.you first (the IZ4 Trademark Licence is accepted there, never here), then: iz4 register" }
        when 'no_evidence'     { "No checkpoint recorded: the register holds no report for revision $rev. Run: iz4 report, then: iz4 register" }
        when 'no_declaration'  { "No checkpoint recorded: the register's report for this revision carries no declaration digest. Make sure {display-name($path)} is committed, then: iz4 report, then: iz4 register" }
        when 'digest_mismatch' { "No checkpoint recorded: the register's evidence for revision $rev carries a different digest from this file. Commit the file as it is, then: iz4 report, then: iz4 register" }
        when 'unauthorized'    { "No checkpoint recorded: the register rejected the token. Mint a new one on the project's Connect CI page, then: iz4 register --token=<token>" }
        default                { 'No checkpoint recorded.' }
    }
    1;
}

# Printed by every 'iz4 register': what registering includes, and that the
# acceptance happens on the site. Nothing here is a prompt, and no command
# is gated on it.
sub trademark-licence-note(--> Str) {
    qq:to/END/.chomp;
    Registering a project on iz4.you includes the IZ4 Trademark Licence
    ({TRADEMARK-LICENCE}): permission to use the IZ4 name and
    badge while the project keeps the foundation intact.
    You accept it on iz4.you when you publish the card, not here. Your
    rights under the Apache License 2.0 are unchanged, and nothing in iz4
    needs registration.
      {TRADEMARK-LICENCE-URL}
    END
}

sub badge-command(Str :$file) is export {
    my %b = badge-info(resolve-target($file));
    head('badge', 'the card link and badge for your README');
    say "card:  {%b<card>}";
    say "badge: {%b<badge>}";
    say '';
    say 'Markdown (paste into README.md):';
    say %b<markdown>;
    say '';
    say 'HTML:';
    say %b<html>;
    say '';
    say 'The badge is served live by the register and renders the card\'s';
    say 'current evidence; embedding it claims nothing the card cannot back.';
    0;
}

sub report-command(Str :$file, Str :$release, Str :$run-id,
                   Bool :$dry-run = False, Bool :$strict = False, Bool :$json = False) is export {
    my $path   = resolve-target($file);
    my %report = collect-report($path, :$release, :$run-id);
    my $body   = json-encode(%report);
    # the preview for a person names what goes; the document itself is what a program reads (--json)
    if $dry-run {
        return say($body) && 0 if $json || !pretty-on();
        answer('report preview', display-name($path),
               [pretty(sprintf('%-13s %s', 'revision', %report<revision>.substr(0, 12))),
                pretty(sprintf('%-13s %s', 'invariants', %report<declaration><invariant_count> // 0)),
                pretty(sprintf('%-13s %s', 'checks', %report<checks>.pairs.sort.map({ "{.key} {.value<outcome>}" }).join(', '))),
                pretty(sprintf('%-13s %s', 'digest', (%report<declaration><digest> // '').substr(0, 12)))],
               para('Evidence only: digests, counts and check outcomes. The text of the IZ4 is never sent.'),
               [next-line('iz4 report', 'sends it, once registered'), "  iz4 report preview --json   the document itself"]);
        return 0;
    }

    my $url = register-url($path)
        // user-error("not connected to a register; run 'iz4 register' for the steps");
    my $token = token-for($url)
        // user-error("no reporting token; run 'iz4 register' for the steps");

    my ($code, $reply) = submit-report($url, $token, $body);
    if 200 <= $code < 300 {
        say "submitted {%report<report_id>} ({display-name($path)} at {%report<revision>.substr(0, 12)})";
        return 0;
    }
    note $code == 0
        ?? "register unreachable: $reply"
        !! "register answered $code: {$reply.substr(0, 300)}";
    $strict ?? 1 !! 0;   # advisory by design: never blocks a pipeline
}
