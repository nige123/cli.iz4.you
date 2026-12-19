# iz4 test: a test for each invariant that has none, drafted with an agent
# where one is here, and otherwise scaffolded for a person to fill in.
unit module IZ4::Command::Test;

use IZ4;
use IZ4::Intent::Document;
use IZ4::Gate::Evidence;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::Command::Test::Drafts;

sub test-command(*@which, Str :$file, Str :$lang, Bool :$list = False, Bool :$draft = True) is export {
    my $path = resolve-target($file);
    my $root = $path.parent;
    my $doc  = check-doc($path);
    user-error("fix the errors 'iz4 check' reports first") if $doc.errors;
    return list-the-evidence($doc, $path) if $list || !$doc.invariants;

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
    say-nothing-was-written($chunks, @only) unless @drafted || @scaffolded;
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
        @own ?? [@rows] !! ["  No project invariants yet; 'iz4 add' finds one."],
        [|para("named: a reviewed test names it; drafted: an agent's draft awaiting review; scaffolded: the born-red placeholder; none: nothing."),
         |para("Evidence that an invariant holds is a test that would fail if it stopped being true; a name alone is not that.")],
        [$some-have-none ?? next-line('iz4 test', 'a test for each invariant that has none') !! next-line('nothing waits on you')]);
    0;
}

# ------------------------------------------------------------ what to write, and in what

#| The invariants named on the command line, by their full names.
sub those-asked-for(IZ4::Intent::Document $doc, IO::Path $path, @which --> List) {
    my $name = display-name($path);
    my @only = @which.map({ resolve-identity($doc, $_) // user-error("no invariant '$_' in $name; 'iz4 test list' shows the names") });
    for @only { user-error("no invariant $_ in $name of its own to test") unless $doc.invariant($_) }
    @only.List;
}

sub language-for(IO::Path $root, Str $asked-for --> Str) {
    my $language = $asked-for // detect-language($root);
    user-error("no scaffold for language '$language'; --lang takes one of {LANGUAGES.join(', ')}")
        unless so $language eq any(LANGUAGES);
    $language;
}

# ------------------------------------------------------------ what was written

sub say-what-was-drafted(Chunks $chunks, @drafted, Str $language, $seconds) {
    $chunks.next;
    say "  Drafted {counted(+@drafted, 'test')} ($language) in {clock($seconds.Int)}, each marked for review on its first line:";
    say "    $_[0]  ($_[1])" for @drafted;
    say "  A draft is not evidence until you have read it, run it, seen that it can fail, and deleted that line.";
}

sub say-what-was-scaffolded(Chunks $chunks, @scaffolded, Str $language, Bool :$asking) {
    $chunks.next;
    say "  Scaffolded {counted(+@scaffolded, 'test')} ($language), each failing until you write the assertion:";
    say "    $_[0]  ($_[1])" for @scaffolded;
    say "  A scaffold is not evidence: 'iz4 check' counts it only once its placeholder is gone.";
    say "  On a terminal with an agent (IZ4_AGENT_CMD), 'iz4 test' drafts the real test for you to approve." unless $asking;
}

sub say-nothing-was-written(Chunks $chunks, @only) {
    $chunks.next;
    return say "  Nothing to write: every invariant already has a test naming it, or its file exists ('iz4 test list')." unless @only;
    say "  Nothing to write: {@only.join(', ')} already ha{@only == 1 ?? 's' !! 've'} a test naming it (or its file exists).";
}

#| The first file that still needs its assertion, or a draft to read.
sub the-one-next-step(@drafted, @scaffolded --> Str) {
    return next-line("read {@drafted[0][0]}", 'run it, see that it can fail, then delete its first line') if @drafted;
    return next-line("write the assertion in {@scaffolded[0][0]}", 'until then it fails, on purpose')   if @scaffolded;
    next-line('iz4 status');
}
