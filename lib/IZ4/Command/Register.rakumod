# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 register, report and badge: the commands that reach the register.
unit module IZ4::Command::Register;

use IZ4::Settings;
use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::CLI::Help;
use IZ4::CLI::Talk;
use IZ4::Core::Words;
use IZ4::Command::Register::Words;
use IZ4::Words;

# ------------------------------------------------------------ iz4 register

sub register-command(Str :$url, Str :$token, Str :$file,
                     Bool :$github = False, Bool :$force = False) is export {
    my $path = resolve-target($file);
    head('register', phrase('register.connect-to-iz4-you'));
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
    say phrase('register.url-saved', file => display-name(save-register-url($path, $url)));
}

sub save-the-token(IO::Path $path, Str $token) {
    my $url = register-url($path)
        // user-error(phrase('register.save-the-url-first'));
    save-token($url, $token);
    say phrase('register.token-saved', store => token-store());
}

#| The GitHub Actions workflow that reports on every push, and the token
#| it needs as a repository secret.
sub set-up-github(IO::Path $path, Str :$token, Bool :$force) {
    my $url = register-url($path)
        // user-error(phrase('register.save-the-url-first-github'));
    say install-github-workflow($path, :$force) eq 'unchanged' ?? phrase('register.workflow-already-set-up') !! phrase('register.workflow-written');

    my $secret = $token // token-for($url);
    return say phrase('register.no-token-for-github') without $secret;
    given set-github-secret($path, $secret) {
        when 'set'   { say phrase('register.secret-stored') }
        when 'no-gh' { say phrase('register.no-github-cli') }
        default      { user-error(phrase('register.secret-not-set', why => $_)) }
    }
    say phrase('register.commit-and-push', file => display-name(register-file($path)));
}

#| Plain 'iz4 register': connected and with a token, it records a
#| checkpoint; otherwise it says what is missing.  Returns the exit code.
sub checkpoint-or-how-to-connect(IO::Path $path --> Int) {
    my $name = display-name($path);
    my $url  = register-url($path);
    return say-how-to-connect($name) without $url;

    say phrase('register.reports-to', name => $name, url => $url);
    my $token = token-for($url);
    return record-checkpoint($path, $url, $token) with $token;
    say phrase('register.no-token-yet');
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
        note phrase('register.commit-it-first', name => $name);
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
        say phrase('register.submitted', report => %report<report_id>, name => $name, rev => $rev);
        return True;
    }
    note $code == 0 ?? phrase('register.unreachable', reply => $reply) !! phrase('register.answered-to-the-report', code => $code, reply => $reply.substr(0, REGISTER-REPLY));
    note phrase('register.evidence-first');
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
    say phrase('register.already-registered', sequence => json-field($reply, 'sequence'));
    say-the-card($reply);
    0;
}

sub say-the-card(Str $reply) {
    say phrase('register.the-card', card => $_) with json-field($reply, 'card');
}

sub say-the-checkpoint-did-not-reach(Str $reply --> Int) {
    note phrase('register.unreachable', reply => $reply);
    note phrase('register.did-not-reach');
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
    head('badge', phrase('register.the-badge-for-your-readme'));
    say "card:  {%badge<card>}";
    say "badge: {%badge<badge>}";
    say '';
    say phrase('register.paste-into-readme');
    say %badge<markdown>;
    say '';
    say 'HTML:';
    say %badge<html>;
    say '';
    .say for the-badge-is-live();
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
        // user-error(phrase('core.not-connected'));
    my $token = token-for($url)
        // user-error(phrase('register.no-token'));

    my ($code, $reply) = submit-report($url, $token, $body);
    if 200 <= $code < 300 {
        say phrase('register.submitted', report => %report<report_id>, name => $name, rev => %report<revision>.substr(0, SHORT-ID));
        return 0;
    }
    note $code == 0 ?? phrase('register.unreachable', reply => $reply) !! answered($code, $reply.substr(0, REGISTER-REPLY));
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
           para(phrase('register.evidence-only')),
           [next-line('iz4 report', phrase('register.sends-it')), phrase('register.the-document')]);
    0;
}
