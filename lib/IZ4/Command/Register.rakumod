# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 register, report and badge: the commands that reach the register.
unit module IZ4::Command::Register;

use IZ4::Settings;
use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::CLI::Help;
use IZ4::CLI::Talk;
use IZ4::Words;
use IZ4::Command::Register::Words;

# ------------------------------------------------------------ iz4 register

sub register-command(Str :$url, Str :$token, Str :$file,
                     Bool :$github = False, Bool :$force = False) is export {
    my $path = resolve-target($file);
    head('register', CONNECT-TO-IZ4-YOU);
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
    say url-saved(display-name(save-register-url($path, $url)));
}

sub save-the-token(IO::Path $path, Str $token) {
    my $url = register-url($path)
        // user-error(SAVE-THE-URL-FIRST);
    save-token($url, $token);
    say token-saved(token-store());
}

#| The GitHub Actions workflow that reports on every push, and the token
#| it needs as a repository secret.
sub set-up-github(IO::Path $path, Str :$token, Bool :$force) {
    my $url = register-url($path)
        // user-error(SAVE-THE-URL-FIRST-GITHUB);
    say install-github-workflow($path, :$force) eq 'unchanged' ?? WORKFLOW-ALREADY-SET-UP !! WORKFLOW-WRITTEN;

    my $secret = $token // token-for($url);
    return say NO-TOKEN-FOR-GITHUB without $secret;
    given set-github-secret($path, $secret) {
        when 'set'   { say SECRET-STORED }
        when 'no-gh' { say NO-GITHUB-CLI }
        default      { user-error(secret-not-set($_)) }
    }
    say commit-and-push(display-name(register-file($path)));
}

#| Plain 'iz4 register': connected and with a token, it records a
#| checkpoint; otherwise it says what is missing.  Returns the exit code.
sub checkpoint-or-how-to-connect(IO::Path $path --> Int) {
    my $name = display-name($path);
    my $url  = register-url($path);
    return say-how-to-connect($name) without $url;

    say reports-to($name, $url);
    my $token = token-for($url);
    return record-checkpoint($path, $url, $token) with $token;
    say NO-TOKEN-YET;
    0;
}

sub say-how-to-connect(Str $name --> Int) {
    print how-to-connect($name);
    0;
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
        note commit-it-first($name);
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
        say submitted(%report<report_id>, $name, $rev);
        return True;
    }
    note $code == 0 ?? unreachable($reply) !! answered-to-the-report($code, $reply.substr(0, REGISTER-REPLY));
    note EVIDENCE-FIRST;
    False;
}

sub say-it-is-recorded(Str $reply, Str $rev --> Int) {
    my $sequence    = json-field($reply, 'sequence');
    my $predecessor = json-field($reply, 'predecessor');
    say registered($sequence, $rev, $predecessor);
    say-the-card($reply);
    0;
}

sub say-it-was-already-recorded(Str $reply --> Int) {
    say already-registered(json-field($reply, 'sequence'));
    say-the-card($reply);
    0;
}

sub say-the-card(Str $reply) {
    say the-card($_) with json-field($reply, 'card');
}

sub say-the-checkpoint-did-not-reach(Str $reply --> Int) {
    note unreachable($reply);
    note DID-NOT-REACH;
    1;
}

#| The register said no: its own words, then the step that puts it right.
sub say-why-it-was-turned-down($code, Str $reply, Str :$name!, Str :$rev! --> Int) {
    my $error   = json-field($reply, 'error') // '';
    my $message = json-field($reply, 'message') // $reply.substr(0, REGISTER-REPLY);
    note answered($code, $message);
    note turned-down($error, :$name, :$rev);
    1;
}

# ------------------------------------------------------------ iz4 badge

sub badge-command(Str :$file) is export {
    my %badge = badge-info(resolve-target($file));
    head('badge', THE-BADGE-FOR-YOUR-README);
    say "card:  {%badge<card>}";
    say "badge: {%badge<badge>}";
    say '';
    say PASTE-INTO-README;
    say %badge<markdown>;
    say '';
    say 'HTML:';
    say %badge<html>;
    say '';
    .say for THE-BADGE-IS-LIVE;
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
        // user-error(NOT-CONNECTED);
    my $token = token-for($url)
        // user-error(NO-TOKEN);

    my ($code, $reply) = submit-report($url, $token, $body);
    if 200 <= $code < 300 {
        say submitted(%report<report_id>, $name, %report<revision>.substr(0, SHORT-ID));
        return 0;
    }
    note $code == 0 ?? unreachable($reply) !! answered($code, $reply.substr(0, REGISTER-REPLY));
    $strict ?? 1 !! 0;   # advisory by design: never blocks a pipeline
}

#| The preview for a person names what goes; the document itself is what
#| a program reads (--json, or a pipe).
sub preview-the-report(%report, Str $body, Str :$name!, Bool :$json --> Int) {
    if $json or not pretty-on() {
        say $body;
        return 0;
    }
    my sub row(Str $what, $value) { pretty(sprintf('%-13s %s', $what, $value)) }
    answer('report preview', $name,
           [row('revision',   %report<revision>.substr(0, SHORT-ID)),
            row('invariants', %report<declaration><invariant_count> // 0),
            row('checks',     %report<checks>.pairs.sort.map({ "{.key} {.value<outcome>}" }).join(', ')),
            row('digest',     (%report<declaration><digest> // '').substr(0, SHORT-ID))],
           para(EVIDENCE-ONLY),
           [next-line('iz4 report', SENDS-IT), THE-DOCUMENT]);
    0;
}
