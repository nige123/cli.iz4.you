# iz4 init: start the IZ4 for a project, in the person's own words.
unit module IZ4::Command::Init;

use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::Gate;
use IZ4::Coach;
use IZ4::Help;
use IZ4::Launcher;
use IZ4::Assist;
use IZ4::Integrations;
use IZ4::CLI::Talk;
use IZ4::Command::Add;
use IZ4::Command::Suggest;

#| The domain a new IZ4's header names: the one given, IZ4_NAMESPACE, the
#| directory's own name when it reads as a domain; else a person is asked,
#| once.  A script must say it: a domain is one a project answers for, and
#| is never made up.
#| Where init keeps the answers given so far: in the Git directory, outside
#| every tree, so nothing is staged or committed by it.  None without Git.
sub init-draft-file(--> IO::Path) {
    my ($rc, $out, $) = git($*CWD.add('IZ4'), 'rev-parse', '--absolute-git-dir');
    $rc == 0 && $out.trim ne '' ?? $out.trim.IO.add('iz4-init.json') !! IO::Path;
}

sub init-namespace(Str $given, Str :$step = '' --> Str) {
    my $ns = ($given // '').trim.lc || (%*ENV<IZ4_NAMESPACE> // '').trim.lc;
    my $guess = suggested-namespace($*CWD.add('IZ4'));
    if $ns eq '' {
        user-error("iz4 init needs the domain your project answers for, which its invariants are named under: --namespace=your.domain"
            ~ ($guess ?? " (perhaps $guess)" !! '')) unless interactive();
        say "{$step}Which domain does this project answer for? Its invariants are named under it, like honeywillow.com.";
        for ^3 {
            my $answer = (ask("Which domain?" ~ ($guess ?? " [$guess]" !! '') ~ "\n> ") // user-error('no domain given')).trim.lc;
            $answer ||= $guess // '';
            if $answer ne '' && namespace-problem($answer) eq '' { $ns = $answer; last }
            say $answer eq '' ?? 'A domain, like honeywillow.com.' !! "'$answer' cannot be used: {namespace-problem($answer)}";
        }
        user-error('no domain given') if $ns eq '';
    }
    with namespace-problem($ns) -> $why { user-error("'$ns' cannot be this project's domain: $why") if $why }
    $ns;
}

sub init-command(Str :$for-what, Str :$for-who, Str :$namespace, Bool :$agent, Bool :$agents) is export {
    user-error("IZ4 already exists here; not overwriting. 'iz4 status' shows where it stands.") if $*CWD.add('IZ4').e;
    # the title first, then one breath on what is about to happen, so the
    # questions that follow arrive with their reason
    say pretty((pretty-on() ?? diamond() ~ ' ' !! '') ~ "iz4 init: starting the IZ4 for {$*CWD.basename}");
    say '';
    say "  $_" for wrap('An IZ4 says what this software is for, who it is for, and the few promises that must stay true as it changes. Two answers start it, in your own words; the file is plain text, kept beside the code, and yours to edit.', 72);
    say '';
    note "init no longer drafts a specification from the repository; after init, 'iz4 suggest' proposes a few candidate invariants"
        if $agent === True;
    my $talk = interactive();
    my $what = $for-what;
    my $who  = $for-who;
    # the answers so far, kept in the Git directory (never in the tree) so a stopped init picks up where it left off
    my $draft = init-draft-file();
    my %saved = $talk && $draft.defined && $draft.f ?? ((try Rakudo::Internals::JSON.from-json($draft.slurp)) // %()) !! %();
    my sub keep() { .spurt(json-encode(%( |(:for-what($what) if $what.defined), |(:for-who($who) if $who.defined) ))) with $draft }
    if %saved && (!$what.defined || !$who.defined) {
        say "Picking up where you stopped: your answers so far are below.";
        $what //= keep-or-type('Step 1 of 3. This is for:', %saved<for-what>, 'what it is for') if %saved<for-what>;
        keep();
        $who  //= keep-or-type('Step 2 of 3. And it is for:', %saved<for-who>, 'who it is for') if %saved<for-who>;
        keep();
    }
    if !$talk && (!$what.defined || !$who.defined) {
        user-error("iz4 init needs two answers: what this is for, and who it is for.\n"
            ~ "On a terminal it asks; in a script pass --for-what=... --for-who=...");
    }
    if $talk && (!$what.defined || !$who.defined) {
        # Whatever agent is on this machine drafts it with them: 321 is made
        # sure of first, since it is what reaches one.  Nothing is written
        # until the person has seen each answer and kept it or typed their own.
        my %d = (try ensure-driver()) // %();
        say "321 {%d<version>} installed at {%d<path>}: it is how iz4 reaches the agent you already use." if (%d<state> // '') eq 'installed';
        if agent-reachable() && (!$what.defined || !$who.defined) {
            say "Reading this repository with {agent-label()} to draft the IZ4 with you ...";
            my %p = (try agent-purpose($*CWD)) // %();
            if %p {
                $what //= keep-or-type('Step 1 of 3. It looks like this is for:', %p<for-what>, 'what it is for');
                keep();
                $who  //= keep-or-type('Step 2 of 3. And it is for:', %p<for-who>, 'who it is for');
                keep();
            }
            else { say "No draft came back, so two questions instead." }
        }
    }
    $what //= ask-required("Step 1 of 3. What is this for?\n> ", 'what it is for');
    keep() if $talk;
    $who  //= ask-required("Step 2 of 3. Who is it for?\n> ", 'who it is for');
    keep() if $talk;
    my $ns = init-namespace($namespace, :step('Step 3 of 3. '));
    my $path = init(:for-what($what), :for-who($who), :namespace($ns));
    try .unlink with $draft;
    # what is now in place, as a checklist, so the person sees each milestone land
    say '' if $talk;
    say pretty("  ✓ Created {$path.basename} for $ns.");

    # Agent entry points install themselves - don't make the user think.
    # AGENTS.md always; CLAUDE.md and the skill where the repository
    # shows Claude use.  --agents forces all three; --/agents skips.
    if $agents !=== False {
        CATCH { when X::IZ4 { note "agent entry points not installed: {.message}" } }
        my $root      = $*CWD;
        my $claudeish = $root.add('CLAUDE.md').e || $root.add('.claude').d;
        my @sections  = 'AGENTS.md', |(($agents === True || $claudeish) ?? 'CLAUDE.md' !! Empty);
        say pretty("  ✓ $_: {install-agent-section($root.add($_), :$root)}") for @sections;
        say pretty("  ✓ {SKILL-PATH}: {install-skill(:$root)}") if $agents === True || $root.add('.claude').d;
    }

    # The commit hook installs itself too, where this is a Git repository:
    # it is what notices a change to what the software promises and asks
    # the person about it there and then.  IZ4_ENFORCE=0 leaves it out.
    if (%*ENV<IZ4_ENFORCE> // '') ne '0' && git($path, 'rev-parse', '--git-dir')[0] == 0 {
        my $state = try install-gate-hook($path, :enforce);
        say $state.defined
            ?? pretty("  ✓ Commit hook: $state. When a commit changes what this software promises, it asks you about it there and then.")
            !! "  · Commit hook left alone: {$!.message.lines.head}";
    }

    say '';
    calm("What every IZ4 carries",
         'The foundation, word for word, beginning with Invariant Zero: humans first.',
         'Your own promises say when they apply (WHEN), what must remain true (ALWAYS), whose what they protect (PROTECTS), what a change to them requires and how they are checked.',
         :next(['add' => 'one promise, one question at a time',
                'establish NAME' => 'when a promise is agreed: a change to it then waits for your yes',
                'foundation' => 'the words every IZ4 carries']));
    if $talk {
        say '';
        if yes-no(ask('Add an invariant now? [Y/n] '), :default) {
            # with an agent here, it reads the code for the few things worth keeping; else one question at a time
            return agent-reachable() && review-suggestions($path, :quiet) ?? 0 !! coach-into($path);
        }
    }
    0;
}
