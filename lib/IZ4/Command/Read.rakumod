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

# ------------------------------------------------------------ the foundation

#| The foundation as every file carries it; 'restore' writes it into
#| the file when it is missing or altered.
sub foundation-command(Str $file?, Bool :$restore = False) is export {
    return restore-the-foundation(resolve-target($file)) if $restore;

    head('foundation', 'the words every IZ4 carries') if pretty-on();
    mark-solid(%( |FOUNDATION-CARD.map({ .<id> => 'held' }) ));   # the foundation is always held: a closed diamond, never the title's mark
    say 'The foundation:';
    for (FOUNDATION-CARD) -> %card {
        my $is-zero = %card<id> eq INVARIANT-ZERO ?? 'Invariant Zero: the foundation of the foundation' !! '';
        say sprintf('  %d  %-26s%s', %card<legacy>, %card<id>, $is-zero).trim-trailing;
    }
    say '';
    print pretty(foundation-block());
    say '';
    say "(sha256 of the foundation text: {FOUNDATION-CARD-DIGEST.substr(0, SHORT-ID)}; every IZ4 carries it word for word, and no project can change it)";
    0;
}

sub restore-the-foundation(IO::Path $path --> Int) {
    my $name = display-name($path);
    my $what = do given restore-foundation($path) {
        when 'unchanged' { "  · $name: the foundation is already there, word for word" }
        when 'written'   { "  ✓ $name: wrote the foundation after IS FOR WHO?" }
        when 'replaced'  { "  ✓ $name: replaced the foundation with its current words" }
        when 'tidied'    { "  ✓ $name: the foundation was right; the comments around it are brought up to date" }
    };
    my $doc = check-doc($path);
    answer('foundation restore', $name, [pretty($what), "    now: {$doc.foundation-status}"],
           [$doc.foundation-intact ?? pretty('The foundation holds, word for word.') !! next-line('iz4 check')]);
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
    orwith $doc.invariant($id)                  { $sc.record($id, .reach, .text, .because) }
    else                                        { user-error("'$id' was withdrawn; its name is retired") }
    print $sc.brief;
    0;
}

#| 'iz4 show', 'iz4 show PART' and 'iz4 show FILE PART': the file, or one part of it.
sub show-command(Str $a?, Str $b?, Bool :brief($brief-flag) = False) is export {
    my ($file, $part) = $a.defined && looks-like-file($a) ?? ($a, $b) !! (Str, $a);
    user-error("too many arguments") if $b.defined && !$file.defined;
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

    head('log', 'the history of the IZ4') if pretty-on();
    print $text;
    0;
}

sub diff-command(*@args) is export {
    my $file = @args && looks-like-file(@args[0]) ?? @args.shift !! Str;
    user-error("diff takes at most two revisions") if @args > 2;
    my ($rc, $out, $err) = diff-result(resolve-target($file), |@args);
    if $rc == 127 { say $err.trim; return 0 }      # no Git: informational, like log
    # a revision Git does not know is said in iz4's words, with where to find one
    user-error("{@args.map({ "'$_'" }).join(' or ')} is not a revision here; 'iz4 log' lists the IZ4's") if $rc == 128;

    head('diff', 'what changed in the IZ4') if pretty-on();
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
