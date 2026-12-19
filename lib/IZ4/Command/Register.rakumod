# iz4 register, report and badge: the commands that reach the register.
unit module IZ4::Command::Register;

use IZ4::Settings;
use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::CLI::Help;
use IZ4::CLI::Talk;

# ------------------------------------------------------------ iz4 register

sub register-command(Str :$url, Str :$token, Str :$file,
                     Bool :$github = False, Bool :$force = False) is export {
    my $path = resolve-target($file);
    head('register', 'connect this IZ4 to iz4.you');
    save-the-url($path, $url)              if $url.defined;
    save-the-token($path, $token)          if $token.defined;
    set-up-github($path, :$token, :$force) if $github;

    my $setting-up = $url.defined || $token.defined || $github;
    my $rc = $setting-up ?? 0 !! checkpoint-or-how-to-connect($path);
    say '';
    say trademark-licence-note();
    $rc;
}

sub save-the-url(IO::Path $path, Str $url) {
    say "Register URL saved to {display-name(save-register-url($path, $url))}";
}

sub save-the-token(IO::Path $path, Str $token) {
    my $url = register-url($path)
        // user-error("save the reports URL first: iz4 register --url=<reports URL>");
    save-token($url, $token);
    say "Token saved to {token-store()} - outside the repository; do not commit it.";
}

#| The GitHub Actions workflow that reports on every push, and the token
#| it needs as a repository secret.
sub set-up-github(IO::Path $path, Str :$token, Bool :$force) {
    my $url = register-url($path)
        // user-error("save the reports URL first: iz4 register --url=<reports URL> --github");
    say install-github-workflow($path, :$force) eq 'unchanged'
        ?? '.github/workflows/iz4.yml is already set up'
        !! 'Wrote .github/workflows/iz4.yml: every push installs iz4 (runtime cached) and runs iz4 report';

    my $secret = $token // token-for($url);
    return say 'No reporting token yet. Mint one on the Connect CI page, then: iz4 register --token=<token> --github'
        without $secret;
    given set-github-secret($path, $secret) {
        when 'set'   { say 'Stored the token as the repository secret S2R_TOKEN (GitHub CLI).' }
        when 'no-gh' { say 'No GitHub CLI found. Add a repository secret named S2R_TOKEN with your token (Settings > Secrets and variables > Actions).' }
        default      { user-error("the GitHub CLI could not set the secret ($_). Sign in with: gh auth login, then run: iz4 register --github") }
    }
    say "Next: commit and push {display-name(register-file($path))} and .github/workflows/iz4.yml; every push then reports.";
}

#| Plain 'iz4 register': connected and with a token, it records a
#| checkpoint; otherwise it says what is missing.  Returns the exit code.
sub checkpoint-or-how-to-connect(IO::Path $path --> Int) {
    my $name = display-name($path);
    my $url  = register-url($path);
    return say-how-to-connect($name) without $url;

    say "$name reports to $url";
    my $token = token-for($url);
    return record-checkpoint($path, $url, $token) with $token;
    say "No reporting token yet. Mint one on the project's Connect CI page, then:\n  iz4 register --token=<token>";
    0;
}

sub say-how-to-connect(Str $name --> Int) {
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
    0;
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

# ------------------------------------------------------------ a checkpoint

#| A connected 'iz4 register' records a registration checkpoint: this exact
#| declaration, at this revision, mattered now. Evidence for HEAD goes
#| first, so the register has something to bind; then the checkpoint, which
#| the register chains to its predecessor. Every report is evidence for one
#| revision; only this is a registration. Returns the exit code.
sub record-checkpoint(IO::Path $path, Str $url, Str $token --> Int) {
    my $name = display-name($path);
    my ($dirty, $, $) = git($path, 'diff', '--quiet', 'HEAD', '--', $path.basename);
    if $dirty == 1 {
        note "$name has uncommitted changes. A checkpoint records the committed declaration, so commit it first, then: iz4 register";
        return 1;
    }
    my %report = collect-report($path);
    my $rev    = %report<revision>.substr(0, SHORT-ID);
    return 1 unless the-evidence-went-first($url, $token, %report, :$name, :$rev);

    my ($code, $reply) = submit-checkpoint(registrations-url($url), $token, checkpoint-body(%report));
    return say-it-is-recorded($reply, $rev)       if $code == 201;
    return say-it-was-already-recorded($reply)    if $code == 200;
    return say-the-checkpoint-did-not-reach($reply) if $code == 0;
    say-why-it-was-turned-down($code, $reply, :$name, :$rev);
}

sub the-evidence-went-first(Str $url, Str $token, %report, Str :$name!, Str :$rev! --> Bool) {
    my ($code, $reply) = submit-report($url, $token, json-encode(%report));
    if 200 <= $code < 300 {
        say "submitted {%report<report_id>} ($name at $rev)";
        return True;
    }
    note $code == 0
        ?? "register unreachable: $reply"
        !! "register answered $code to the report: {$reply.substr(0, REGISTER-REPLY)}";
    note 'No checkpoint recorded: the register needs evidence for this revision first.';
    False;
}

sub say-it-is-recorded(Str $reply, Str $rev --> Int) {
    my $sequence    = json-field($reply, 'sequence');
    my $predecessor = json-field($reply, 'predecessor');
    say "Registered declaration: checkpoint $sequence (revision $rev"
        ~ ($predecessor.defined ?? ", follows checkpoint $predecessor)" !! ", the first)");
    say-the-card($reply);
    0;
}

sub say-it-was-already-recorded(Str $reply --> Int) {
    say "Registered declaration: checkpoint {json-field($reply, 'sequence')} already records this declaration; nothing new to record.";
    say-the-card($reply);
    0;
}

sub say-the-card(Str $reply) {
    say "card: $_" with json-field($reply, 'card');
}

sub say-the-checkpoint-did-not-reach(Str $reply --> Int) {
    note "register unreachable: $reply";
    note 'No checkpoint recorded. The report went through; run iz4 register again when the register is reachable.';
    1;
}

#| The register said no: its own words, then the step that puts it right.
sub say-why-it-was-turned-down($code, Str $reply, Str :$name!, Str :$rev! --> Int) {
    my $error   = json-field($reply, 'error') // '';
    my $message = json-field($reply, 'message') // $reply.substr(0, REGISTER-REPLY);
    note "register answered $code: $message";
    note do given $error {
        when 'not_registered'  { "No checkpoint recorded. Publish the project's card on iz4.you first (the IZ4 Trademark Licence is accepted there, never here), then: iz4 register" }
        when 'no_evidence'     { "No checkpoint recorded: the register holds no report for revision $rev. Run: iz4 report, then: iz4 register" }
        when 'no_declaration'  { "No checkpoint recorded: the register's report for this revision carries no declaration digest. Make sure $name is committed, then: iz4 report, then: iz4 register" }
        when 'digest_mismatch' { "No checkpoint recorded: the register's evidence for revision $rev carries a different digest from this file. Commit the file as it is, then: iz4 report, then: iz4 register" }
        when 'unauthorized'    { "No checkpoint recorded: the register rejected the token. Mint a new one on the project's Connect CI page, then: iz4 register --token=<token>" }
        default                { 'No checkpoint recorded.' }
    }
    1;
}

# ------------------------------------------------------------ iz4 badge

sub badge-command(Str :$file) is export {
    my %badge = badge-info(resolve-target($file));
    head('badge', 'the card link and badge for your README');
    say "card:  {%badge<card>}";
    say "badge: {%badge<badge>}";
    say '';
    say 'Markdown (paste into README.md):';
    say %badge<markdown>;
    say '';
    say 'HTML:';
    say %badge<html>;
    say '';
    say 'The badge is served live by the register and renders the card\'s';
    say 'current evidence; embedding it claims nothing the card cannot back.';
    0;
}

# ------------------------------------------------------------ iz4 report

sub report-command(Str :$file, Str :$release, Str :$run-id,
                   Bool :$dry-run = False, Bool :$strict = False, Bool :$json = False) is export {
    my $path   = resolve-target($file);
    my $name   = display-name($path);
    my %report = collect-report($path, :$release, :$run-id);
    my $body   = json-encode(%report);
    return preview-the-report(%report, $body, :$name, :$json) if $dry-run;

    my $url = register-url($path)
        // user-error("not connected to a register; run 'iz4 register' for the steps");
    my $token = token-for($url)
        // user-error("no reporting token; run 'iz4 register' for the steps");

    my ($code, $reply) = submit-report($url, $token, $body);
    if 200 <= $code < 300 {
        say "submitted {%report<report_id>} ($name at {%report<revision>.substr(0, SHORT-ID)})";
        return 0;
    }
    note $code == 0
        ?? "register unreachable: $reply"
        !! "register answered $code: {$reply.substr(0, REGISTER-REPLY)}";
    $strict ?? 1 !! 0;   # advisory by design: never blocks a pipeline
}

#| The preview for a person names what goes; the document itself is what
#| a program reads (--json, or a pipe).
sub preview-the-report(%report, Str $body, Str :$name!, Bool :$json --> Int) {
    if $json || !pretty-on() {
        say $body;
        return 0;
    }
    my sub row(Str $what, $value) { pretty(sprintf('%-13s %s', $what, $value)) }
    answer('report preview', $name,
           [row('revision',   %report<revision>.substr(0, SHORT-ID)),
            row('invariants', %report<declaration><invariant_count> // 0),
            row('checks',     %report<checks>.pairs.sort.map({ "{.key} {.value<outcome>}" }).join(', ')),
            row('digest',     (%report<declaration><digest> // '').substr(0, SHORT-ID))],
           para('Evidence only: digests, counts and check outcomes. The text of the IZ4 is never sent.'),
           [next-line('iz4 report', 'sends it, once registered'), "  iz4 report preview --json   the document itself"]);
    0;
}
