# The commands that only read: the foundation, the invariants, one part of
# the file, its history, and iz4's own version.
unit module IZ4::Command::Read;

use IZ4;
use IZ4::Document;
use IZ4::Help;
use IZ4::Screen;
use IZ4::CLI::Talk;
use IZ4::CLI::Marks;

#| The foundation as every file carries it; 'restore' writes it into
#| the file when it is missing or altered.
sub foundation-command(Str $file?, Bool :$restore = False) is export {
    unless $restore {
        head('foundation', 'the words every IZ4 carries') if pretty-on();
        mark-solid(%( |FOUNDATION-CARD.map({ .<id> => 'held' }) ));   # the foundation is always held: a closed diamond, never the title's mark
        say 'The foundation:';
        for (FOUNDATION-CARD) -> %f {
            say sprintf('  %d  %-26s%s', %f<legacy>, %f<id>, %f<id> eq INVARIANT-ZERO ?? 'Invariant Zero: the foundation of the foundation' !! '').trim-trailing;
        }
        say '';
        print pretty(foundation-block());
        say '';
        say "(sha256 of the foundation text: {FOUNDATION-CARD-DIGEST.substr(0, 12)}; every IZ4 carries it word for word, and no project can change it)";
        return 0;
    }
    my $path = resolve-target($file);
    my $what = do given restore-foundation($path) {
        when 'unchanged' { "  · {display-name($path)}: the foundation is already there, word for word" }
        when 'written'   { "  ✓ {display-name($path)}: wrote the foundation after IS FOR WHO?" }
        when 'replaced'  { "  ✓ {display-name($path)}: replaced the foundation with its current words" }
        when 'tidied'    { "  ✓ {display-name($path)}: the foundation was right; the comments around it are brought up to date" }
    };
    my $doc = check-doc($path);
    answer('foundation restore', display-name($path), [pretty($what), "    now: {$doc.foundation-status}"],
           [$doc.foundation-intact ?? pretty('The foundation holds, word for word.') !! next-line('iz4 check')]);
    $doc.foundation-intact ?? 0 !! 1;
}

sub invariants-command(Str $file?, Bool :brief($brief-flag) = False) is export {
    my $path = resolve-target($file);
    if brief-wanted($brief-flag) {
        # the names, the foundation first: foundation NAME / promise NAME established|exploring
        my $doc = check-doc($path);
        my $sc = Screen.new(:command<invariants>);
        $sc.record('foundation', .<id>) for FOUNDATION-CARD;
        $sc.record('promise', .id, .exploring ?? 'exploring' !! 'established') for $doc.invariants.grep(*.id.defined);
        print $sc.brief;
        return 0;
    }
    mark-held($path);
    head('invariants', display-name($path)) if pretty-on();
    print pretty(effective-text(check-doc($path), :name(display-name($path))));
    0;
}

sub show-invariant-command(Str $which, Str :$file, Bool :brief($brief-flag) = False) is export {
    if brief-wanted($brief-flag) {
        # one record: NAME, WHEN, ALWAYS, PROTECTS
        my $path = resolve-target($file);
        my $doc  = check-doc($path);
        my $id   = resolve-identity($doc, $which) // user-error("no invariant '$which' in {$path.basename}; 'iz4 invariants --brief' lists the names");
        my $sc = Screen.new(:command<show>);
        with FOUNDATION-CARD.first({ .<id> eq $id }) { $sc.record($id, .<when>, .<always>.join('; '), .<protects>.join('; ')) }
        orwith $doc.invariant($id) { $sc.record($id, .reach, .text, .because) }
        else { user-error("'$id' was withdrawn; its name is retired") }
        print $sc.brief;
        return 0;
    }
    mark-held(resolve-target($file));
    my $text = invariant-text(resolve-target($file), $which);
    head('show', $which) if pretty-on();
    print pretty($text);
    0;
}

sub show-command(Str $a?, Str $b?, Bool :brief($brief-flag) = False) is export {
    my ($file, $part) = $a.defined && looks-like-file($a) ?? ($a, $b) !! (Str, $a);
    user-error("too many arguments") if $b.defined && !$file.defined;
    # the pipeline form is the text itself, never dressed
    return print(show-text(resolve-target($file), $part)) && 0 if brief-wanted($brief-flag);
    mark-held(resolve-target($file));
    head('show', $part // display-name(resolve-target($file))) if pretty-on();
    print pretty(show-text(resolve-target($file), $part));
    0;
}

sub log-command(Str $file?, Bool :brief($brief-flag) = False) is export {
    # the pipeline form: date, revision, subject, tab-separated
    return print(log-text(resolve-target($file)).lines.map({ .split('  ', 3).join("\t") ~ "\n" }).join) && 0 if brief-wanted($brief-flag);
    my $text = log-text(resolve-target($file));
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

sub version-command(Bool :brief($brief-flag) = False) is export {
    return say VERSION if brief-wanted($brief-flag);
    # a script reads 'iz4 X.Y.Z (rev)' from a pipe; a person gets the title's dress
    my $v = "iz4 {VERSION}" ~ (own-revision() andthen " ($_)" orelse '');
    say pretty-on() ?? Screen.new(:heading($v)).title-line !! $v;
}

sub completion-command(Str $shell) is export {
    user-error("iz4 completion knows bash, zsh and fish, not '$shell'") unless $shell eq any(<bash zsh fish>);
    print completion-script($shell);
    0;
}
