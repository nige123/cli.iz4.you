# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 test: a test for each invariant that has none, drafted with an agent
# where one is here, and otherwise scaffolded for a person to fill in.
unit module IZ4::Command::Test;

use IZ4;
use IZ4::Intent::Document;
use IZ4::Gate::Evidence;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::Command::Test::Drafts;
use IZ4::Command::Test::Words;

sub test-command(*@which, Str :$file, Str :$lang, Bool :$list = False, Bool :$draft = True) is export {
    my $path = resolve-target($file);
    my $root = $path.parent;
    my $doc  = check-doc($path);
    user-error("fix the errors 'iz4 check' reports first") if $doc.errors;
    return list-the-evidence($doc, $path) if $list or not $doc.invariants;

    my @only     = those-asked-for($doc, $path, @which);
    my $language = language-for($root, $lang);
    head('test', display-name($path));

    my $asking = $draft && interactive();
    my $chunks = Chunks.new;
    my $drafts = Drafts.new(:$doc, :$root, :$language, :@only, :$chunks);
    $drafts.offer-each if $asking;
    my @drafted    = $drafts.written;
    my @scaffolded = write-scaffolds($doc, $root, :lang($language), :@only);

    say-what-was-drafted($chunks, @drafted, $language, $drafts.seconds) if @drafted;
    say-what-was-scaffolded($chunks, @scaffolded, $language, :$asking)  if @scaffolded;
    say-nothing-was-written($chunks, @only) if not @drafted and not @scaffolded;
    say '';
    say the-one-next-step(@drafted, @scaffolded);
    0;
}

# ------------------------------------------------------------ iz4 test list

#| Each invariant of its own and the evidence it has; nothing is written.
sub list-the-evidence(IZ4::Intent::Document $doc, IO::Path $path --> Int) {
    my %evidence = evidence-for($doc, $path.parent);
    my @own      = $doc.invariants.grep(*.id.defined);
    my $width    = @own.map(*.id.chars).max // 0;
    my @rows     = @own.map({
        sprintf('  %-10s %-*s  %s', %evidence<state>{.id}, $width, .id, (%evidence<files>{.id} // ()).join(', ')).trim-trailing
    });
    my $some-have-none = so @own.grep({ %evidence<state>{.id} eq 'none' });
    answer('test list', display-name($path),
        @own ?? [@rows] !! [NO-INVARIANTS-YET],
        [|WHAT-THE-STATES-MEAN.map({ |para($_) })],
        [$some-have-none ?? next-line('iz4 test', A-TEST-FOR-EACH) !! next-line(NOTHING-WAITS-ON-YOU)]);
    0;
}

# ------------------------------------------------------------ what to write, and in what

#| The invariants named on the command line, by their full names.
sub those-asked-for(IZ4::Intent::Document $doc, IO::Path $path, @which --> List) {
    my $name = display-name($path);
    my @only = @which.map({ resolve-identity($doc, $_) // user-error(no-invariant-to-test($_, $name)) });
    for @only { user-error(not-its-own($_, $name)) unless $doc.invariant($_) }
    @only.List;
}

sub language-for(IO::Path $root, Str $asked-for --> Str) {
    my $language = $asked-for // detect-language($root);
    user-error(no-scaffold-for($language, LANGUAGES)) unless so $language eq any(LANGUAGES);
    $language;
}

# ------------------------------------------------------------ what was written

sub say-what-was-drafted(Chunks $chunks, @drafted, Str $language, $seconds) {
    $chunks.next;
    say drafted(+@drafted, $language, clock($seconds.Int));
    say "    $_[0]  ($_[1])" for @drafted;
    say A-DRAFT-IS-NOT-EVIDENCE;
}

sub say-what-was-scaffolded(Chunks $chunks, @scaffolded, Str $language, Bool :$asking) {
    $chunks.next;
    say scaffolded(+@scaffolded, $language);
    say "    $_[0]  ($_[1])" for @scaffolded;
    say A-SCAFFOLD-IS-NOT-EVIDENCE;
    say AN-AGENT-COULD-DRAFT unless $asking;
}

sub say-nothing-was-written(Chunks $chunks, @only) {
    $chunks.next;
    return say NOTHING-TO-WRITE unless @only;
    say already-has-a-test(@only);
}

#| The first file that still needs its assertion, or a draft to read.
sub the-one-next-step(@drafted, @scaffolded --> Str) {
    return next-line(read-it(@drafted[0][0]), RUN-IT-SEE-IT-FAIL)                     if @drafted;
    return next-line(write-the-assertion-in(@scaffolded[0][0]), IT-FAILS-ON-PURPOSE) if @scaffolded;
    next-line('iz4 status');
}
