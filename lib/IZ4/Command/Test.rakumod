# iz4 test: a test for each invariant that has none, drafted with an agent
# where one is here, and otherwise scaffolded for a person to fill in.
unit module IZ4::Command::Test;

use IZ4;
use IZ4::Evidence;
use IZ4::Launcher;
use IZ4::Assist;
use IZ4::CLI::Talk;
use IZ4::CLI::Progress;
use IZ4::CLI::Naming;

sub test-command(*@which, Str :$file, Str :$lang, Bool :$list = False, Bool :$draft = True) is export {
    my $path = resolve-target($file);
    my $root = $path.parent;
    my $doc  = check-doc($path);
    user-error("fix the errors 'iz4 check' reports first") if $doc.errors;
    my %ev = evidence-for($doc, $root);
    if $list || !$doc.invariants {
        my @own = $doc.invariants.grep(*.id.defined);
        my $w = (@own.map(*.id.chars).max // 0);
        answer('test list', display-name($path),
            @own ?? [@own.map({ sprintf('  %-10s %-*s  %s', %ev<state>{.id}, $w, .id, (%ev<files>{.id} // ()).join(', ')).trim-trailing })]
                 !! ["  No project invariants yet; 'iz4 add' finds one."],
            [|para("named: a reviewed test names it; drafted: an agent's draft awaiting review; scaffolded: the born-red placeholder; none: nothing."),
             |para("Evidence that an invariant holds is a test that would fail if it stopped being true; a name alone is not that.")],
            [@own.grep({ %ev<state>{.id} eq 'none' }) ?? next-line('iz4 test', 'a test for each invariant that has none') !! next-line('nothing waits on you')]);
        return 0;
    }
    my @only = @which.map({ resolve-identity($doc, $_) // user-error("no invariant '$_' in {display-name($path)}; 'iz4 test list' shows the names") });
    for @only { user-error("no invariant $_ in {display-name($path)} of its own to test") unless $doc.invariant($_) }
    my $language = $lang // detect-language($root);
    user-error("no scaffold for language '$language'; --lang takes one of {LANGUAGES.join(', ')}")
        unless so $language eq any(LANGUAGES);
    head('test', display-name($path));
    my $said = False;
    my sub gap() { say '' if $said; $said = True }

    # With an agent and a person present, draft the real test and ask;
    # a draft is written only on a yes, and is marked for review.
    my @drafted;
    my $drafting = 0;
    if $draft && interactive() && !agent-reachable() { gap(); say "  No agent to draft with (321, or your own IZ4_AGENT_CMD): writing scaffolds for you to fill in." }
    if $draft && interactive() && agent-reachable() {
        my $layout = gather-context($root);
        my @todo = $doc.invariants.grep({ .id.defined && (!@only || .id eq any(@only)) && %ev<state>{.id} eq 'none'
                                          && !$root.add(scaffold($language, $_)[0]).e });
        for @todo.kv -> $k, $inv {
            my $n = $inv.id;
            my ($rel, $) = scaffold($language, $inv);
            gap();
            say "{heading-of($doc)} $n: {$inv.text}";
            my $t0 = now;
            my $d = try while-waiting("your agent ({agent-short()}) is drafting $rel" ~ (@todo > 1 ?? ", {$k + 1} of {+@todo}" !! ''),
                { agent-draft($doc, $inv, $root, :lang($language), :path($rel), :$layout) });
            $drafting += now - $t0;
            without $d { say "  no draft: {$!.message.lines.head}; a scaffold will be written instead"; next }
            with $d<cannot> { say "  the agent declined: $_"; say "  a scaffold will be written instead"; next }
            say '';
            say $d<text>.lines.map({ "    $_" }).join("\n");
            say '';
            my $answer = (ask("Write it to $rel, marked for your review? [Y/n/q] ") // 'q').trim.lc;
            last if $answer.starts-with('q');
            next if $answer.starts-with('n');
            $root.add($rel).parent.mkdir;
            $root.add($rel).spurt(marked-draft($language, $d<text>));
            @drafted.push: ($rel, $n);
        }
        %ev = evidence-for($doc, $root);
    }
    my @done = write-scaffolds($doc, $root, :lang($language), :@only);
    if @drafted {
        gap();
        say "  Drafted {+@drafted} test{+@drafted == 1 ?? '' !! 's'} ($language) in {sprintf('%d:%02d', $drafting.Int div 60, $drafting.Int mod 60)}, each marked for review on its first line:";
        say "    $_[0]  ($_[1])" for @drafted;
        say "  A draft is not evidence until you have read it, run it, seen that it can fail, and deleted that line.";
    }
    if @done {
        gap();
        say "  Scaffolded {+@done} test{+@done == 1 ?? '' !! 's'} ($language), each failing until you write the assertion:";
        say "    $_[0]  ($_[1])" for @done;
        say "  A scaffold is not evidence: 'iz4 check' counts it only once its placeholder is gone.";
        say "  On a terminal with an agent (IZ4_AGENT_CMD), 'iz4 test' drafts the real test for you to approve." unless $draft && interactive();
    }
    unless @drafted || @done {
        gap();
        say '  ' ~ @only
            ?? "Nothing to write: {@only.join(', ')} already ha{@only == 1 ?? 's' !! 've'} a test naming it (or its file exists)."
            !! "Nothing to write: every invariant already has a test naming it, or its file exists ('iz4 test list').";
    }
    # the one next step: the first file that still needs its assertion, or a draft to read
    say '';
    say @drafted ?? next-line("read {@drafted[0][0]}", 'run it, see that it can fail, then delete its first line')
                 !! @done ?? next-line("write the assertion in {@done[0][0]}", 'until then it fails, on purpose')
                 !! next-line('iz4 status');
    0;
}
