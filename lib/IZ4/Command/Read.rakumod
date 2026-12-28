# Copyright Nige Ltd. Author: Nigel Hamilton.
# The commands that only read: the foundation, the invariants, one part of
# the file, its history, and iz4's own version.
unit module IZ4::Command::Read;

use IZ4::Settings;
use IZ4;
use IZ4::Intent::Document;
use IZ4::CLI::Help;
use IZ4::CLI::Screen;
use IZ4::CLI::Talk;
use IZ4::CLI::Marks;
use IZ4::Command::Read::Words;
use IZ4::Words;

# ------------------------------------------------------------ the foundation

#| The foundation as every file carries it; 'restore' writes it into
#| the file when it is missing or altered.
sub foundation-command(Str $file?, Bool :$restore = False) is export {
    return restore-the-foundation(resolve-target($file)) if $restore;

    head('foundation', phrase('read.the-words-every-iz4-carries')) if pretty-on();
    mark-solid(%( |FOUNDATION-CARD.map({ .<id> => 'held' }) ));   # the foundation is always held: a closed diamond, never the title's mark
    say phrase('read.the-foundation');
    for (FOUNDATION-CARD) -> %card {
        my $is-zero = %card<id> eq INVARIANT-ZERO ?? phrase('read.invariant-zero-is') !! '';
        say sprintf('  %d  %-26s%s', %card<order>, %card<id>, $is-zero).trim-trailing;
    }
    say '';
    print pretty(foundation-block());
    say '';
    say phrase('read.the-foundation-digest', digest => FOUNDATION-CARD-DIGEST.substr(0, SHORT-ID));
    0;
}

sub restore-the-foundation(IO::Path $path --> Int) {
    my $name = display-name($path);
    my $what = restored(restore-foundation($path), $name);
    my $doc = check-doc($path);
    answer('foundation restore', $name, [pretty($what), phrase('read.now-it-is', status => $doc.foundation-status)],
           [$doc.foundation-intact ?? pretty(phrase('read.the-foundation-holds')) !! next-line('iz4 check')]);
    $doc.foundation-intact ?? 0 !! 1;
}

# ------------------------------------------------------------ the invariants

sub invariants-command(Str $file?, Bool :brief($brief-flag) = False) is export {
    my $path = resolve-target($file);
    return print-the-names($path) if brief-wanted($brief-flag);

    mark-held($path);
    head('invariants', display-name($path)) if pretty-on();
    print pretty(effective-text(check-doc($path), :name(display-name($path))));
    0;
}

#| The names, the foundation first: foundation NAME, then
#| promise NAME established|exploring.
sub print-the-names(IO::Path $path --> Int) {
    my $sc = Screen.new(:command<invariants>);
    $sc.record('foundation', .<id>) for FOUNDATION-CARD;
    $sc.record('promise', .id, .exploring ?? 'exploring' !! 'established') for check-doc($path).invariants.grep(*.id.defined);
    print $sc.brief;
    0;
}

sub show-invariant-command(Str $which, Str :$file, Bool :brief($brief-flag) = False) is export {
    my $path = resolve-target($file);
    return print-one-record($path, $which) if brief-wanted($brief-flag);

    mark-held($path);
    my $text = invariant-text($path, $which);
    head('show', $which) if pretty-on();
    print pretty($text);
    0;
}

#| One record: NAME, WHEN, ALWAYS, PROTECTS.
sub print-one-record(IO::Path $path, Str $which --> Int) {
    my $doc = check-doc($path);
    my $id  = resolve-identity($doc, $which)
        // user-error("no invariant '$which' in {$path.basename}; 'iz4 invariants --brief' lists the names");
    my $sc = Screen.new(:command<show>);
    with FOUNDATION-CARD.first({ .<id> eq $id }) { $sc.record($id, .<when>, .<always>.join('; '), .<protects>.join('; ')) }
    orwith $doc.invariant($id)                  { $sc.record($id, .when, .always, .protects) }
    else                                        { user-error("'$id' was withdrawn; its name is retired") }
    print $sc.brief;
    0;
}

#| 'iz4 show', 'iz4 show PART' and 'iz4 show FILE PART': the file, or one part of it.
sub show-command(Str $a?, Str $b?, Bool :brief($brief-flag) = False) is export {
    my ($file, $part) = $a.defined && looks-like-file($a) ?? ($a, $b) !! (Str, $a);
    user-error("too many arguments") if $b.defined and not $file.defined;
    my $path = resolve-target($file);
    # the pipeline form is the text itself, never dressed
    if brief-wanted($brief-flag) { print show-text($path, $part); return 0 }

    mark-held($path);
    head('show', $part // display-name($path)) if pretty-on();
    print pretty(show-text($path, $part));
    0;
}

# ------------------------------------------------------------ its history

sub log-command(Str $file?, Bool :brief($brief-flag) = False) is export {
    my $text = log-text(resolve-target($file));
    # the pipeline form: date, revision, subject, tab-separated
    if brief-wanted($brief-flag) { print $text.lines.map({ .split('  ', 3).join("\t") ~ "\n" }).join; return 0 }

    head('log', phrase('read.the-history')) if pretty-on();
    print $text;
    0;
}

sub diff-command(*@args) is export {
    my $file = @args && looks-like-file(@args[0]) ?? @args.shift !! Str;
    user-error(phrase('read.at-most-two')) if @args > 2;
    my ($rc, $out, $err) = diff-result(resolve-target($file), |@args);
    if $rc == 127 { say $err.trim; return 0 }      # no Git: informational, like log
    # a revision Git does not know is said in iz4's words, with where to find one
    user-error(not-a-revision(@args)) if $rc == 128;

    head('diff', phrase('read.what-changed')) if pretty-on();
    print $out;
    note $err.trim if $err.trim ne '';
    $rc;
}

# ------------------------------------------------------------ iz4 itself

sub version-command(Bool :brief($brief-flag) = False) is export {
    return say VERSION if brief-wanted($brief-flag);
    # a script reads 'iz4 X.Y.Z (rev)' from a pipe; a person gets the title's dress
    my $version = "iz4 {VERSION}" ~ (own-revision() andthen " ($_)" orelse '');
    say pretty-on() ?? Screen.new(:heading($version)).title-line !! $version;
}

sub completion-command(Str $shell) is export {
    user-error("iz4 completion knows bash, zsh and fish, not '$shell'") unless $shell eq any(<bash zsh fish>);
    print completion-script($shell);
    0;
}
