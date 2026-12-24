# Copyright Nige Ltd. Author: Nigel Hamilton.
# iz4 init: start the IZ4 for a project, in the person's own words.
unit module IZ4::Command::Init;

use IZ4;
use IZ4::Register;
use IZ4::Git;
use IZ4::Gate;
use IZ4::Intent::Coach;
use IZ4::CLI::Help;
use IZ4::Agents::Launcher;
use IZ4::Agents::Assist;
use IZ4::Agents::Integrations;
use IZ4::CLI::Talk;
use IZ4::Command::Add;
use IZ4::Command::Suggest;
use IZ4::Command::Init::Words;
use IZ4::Words;

sub init-command(Str :$for-what, Str :$for-who, Str :$namespace, Bool :$agent, Bool :$agents) is export {
    user-error(phrase('init.already-an-iz4')) if $*CWD.add('IZ4').e;
    say-what-init-is-for();
    note phrase('init.no-longer-drafts') if $agent === True;

    my $answers = two-answers(:$for-what, :$for-who);
    my $domain  = init-namespace($namespace, :step(phrase('init.step-three')));
    my $path    = init(:for-what($answers.what), :for-who($answers.who), :namespace($domain));
    $answers.forget;

    # what is now in place, as a checklist, so the person sees each milestone land
    say '' if $answers.talk;
    say pretty(phrase('init.created', file => $path.basename, domain => $domain));
    install-entry-points($agents);
    install-commit-hook($path);
    say '';
    say-what-every-iz4-carries();

    return 0 unless $answers.talk;
    say '';
    return 0 unless yes-no(ask(phrase('init.add-one-now')), :default);
    # with an agent here, it reads the code for the few things worth keeping; else one question at a time
    agent-reachable() && review-suggestions($path, :quiet) ?? 0 !! coach-into($path);
}

#| The title first, then one breath on what is about to happen, so the
#| questions that follow arrive with their reason.
sub say-what-init-is-for() {
    say pretty((pretty-on() ?? diamond() ~ ' ' !! '') ~ phrase('init.starting-the-iz4-for', project => $*CWD.basename));
    say '';
    say "  $_" for wrap(phrase('init.what-init-does'), 72);
    say '';
}

sub say-what-every-iz4-carries() {
    calm(phrase('init.what-every-iz4-carries'), phrase('init.the-foundation-first'), phrase('init.your-own-promises'), :next(what-comes-next().Array));
}

# ------------------------------------------------------------ the two answers

#| What this is for and who it is for, kept as they are given so that an
#| init that was stopped picks up where it left off.
class Answers {
    has Str      $.what is rw;
    has Str      $.who  is rw;
    has IO::Path $.draft;       # where the answers so far are kept; none without Git
    has Bool     $.talk;        # a person is here to ask

    method both(--> Bool) { $!what.defined && $!who.defined }

    #| What a stopped init left, where a person is here to pick it up.
    method saved(--> Hash) {
        return %() unless $!talk;
        return %() unless $!draft.defined;
        return %() unless $!draft.f;
        (try Rakudo::Internals::JSON.from-json($!draft.slurp)) // %();
    }

    method keep() {
        my %so-far = |(:for-what($!what) if $!what.defined), |(:for-who($!who) if $!who.defined);
        .spurt(json-encode(%so-far)) with $!draft;
    }

    method forget() { try .unlink with $!draft }

    #| Show each drafted answer that is still wanted; the person keeps it or
    #| types their own.  Nothing is written until they have seen it.
    method offer(%drafted, Str :$what-lead!, Str :$who-lead!) {
        $!what //= keep-or-type($what-lead, %drafted<for-what>, phrase('init.what-it-is-for')) if %drafted<for-what>;
        self.keep;
        $!who  //= keep-or-type($who-lead, %drafted<for-who>, phrase('init.who-it-is-for')) if %drafted<for-who>;
        self.keep;
    }
}

#| Where init keeps the answers given so far: in the Git directory, outside
#| every tree, so nothing is staged or committed by it.  None without Git.
sub init-draft-file(--> IO::Path) {
    my ($rc, $out, $) = git($*CWD.add('IZ4'), 'rev-parse', '--absolute-git-dir');
    $rc == 0 && $out.trim ne '' ?? $out.trim.IO.add('iz4-init.json') !! IO::Path;
}

#| The two answers, by whichever way gets them: given as options, picked
#| up from an init that was stopped, drafted with an agent, or asked for.
sub two-answers(Str :$for-what, Str :$for-who --> Answers) {
    my $answers = Answers.new(:what($for-what), :who($for-who), :draft(init-draft-file()), :talk(interactive()));
    pick-up-where-stopped($answers) unless $answers.both;
    user-error(phrase('init.two-answers-needed')) if not $answers.both and not $answers.talk;
    draft-with-an-agent($answers) unless $answers.both;

    $answers.what //= ask-required(phrase('init.ask-what-it-is-for'), phrase('init.what-it-is-for'));
    $answers.keep if $answers.talk;
    $answers.who  //= ask-required(phrase('init.ask-who-it-is-for'), phrase('init.who-it-is-for'));
    $answers.keep if $answers.talk;
    $answers;
}

sub pick-up-where-stopped(Answers $answers) {
    my %saved = $answers.saved;
    return unless %saved;
    say phrase('init.picking-up');
    $answers.offer(%saved, :what-lead(phrase('init.this-is-for')), :who-lead(phrase('init.and-it-is-for')));
}

#| Whatever agent is on this machine drafts the answers with the person:
#| 321 is made sure of first, since it is what reaches one.
sub draft-with-an-agent(Answers $answers) {
    my %driver = (try ensure-driver()) // %();
    say the-driver-is-installed(%driver) if (%driver<state> // '') eq 'installed';
    return unless agent-reachable();

    say phrase('init.reading-with', agent => agent-label());
    my %drafted = (try agent-purpose($*CWD)) // %();
    return say phrase('init.no-draft') unless %drafted;
    $answers.offer(%drafted, :what-lead(phrase('init.looks-like')), :who-lead(phrase('init.and-it-is-for')));
}

# ------------------------------------------------------------ the domain

#| The domain a new IZ4's header names: the one given, IZ4_NAMESPACE, the
#| directory's own name when it reads as a domain; else a person is asked,
#| once.  A script must say it: a domain is one a project answers for, and
#| is never made up.
sub init-namespace(Str $given, Str :$step = '' --> Str) {
    my $domain = ($given // '').trim.lc || (%*ENV<IZ4_NAMESPACE> // '').trim.lc;
    $domain = ask-for-the-domain(:$step) if $domain eq '';
    with namespace-problem($domain) -> $why { user-error(phrase('init.cannot-be-the-domain', domain => $domain, why => $why)) if $why }
    $domain;
}

sub ask-for-the-domain(Str :$step --> Str) {
    my $guess = suggested-namespace($*CWD.add('IZ4'));
    user-error(the-domain-is-needed($guess)) unless interactive();
    say phrase('init.which-domain-does-it-answer-for', step => $step);
    for ^3 {
        my $answer = (ask(which-domain($guess)) // user-error(phrase('init.no-domain-given'))).trim.lc;
        $answer ||= $guess // '';
        return $answer if $answer ne '' and namespace-problem($answer) eq '';
        say $answer eq '' ?? phrase('init.a-domain-like') !! phrase('init.cannot-be-used', answer => $answer, why => namespace-problem($answer));
    }
    user-error(phrase('init.no-domain-given'));
}

# ------------------------------------------------------------ what installs itself

#| Agent entry points install themselves, so nobody has to think about
#| them.  AGENTS.md always; CLAUDE.md and the skill where the repository
#| shows Claude use.  --agents forces all three; --/agents skips.
sub install-entry-points(Bool $agents) {
    return if $agents === False;
    my $root      = $*CWD;
    my $claudeish = $root.add('CLAUDE.md').e || $root.add('.claude').d;
    my @sections  = 'AGENTS.md', |(($agents === True || $claudeish) ?? 'CLAUDE.md' !! Empty);
    say pretty(installed($_, install-agent-section($root.add($_), :$root))) for @sections;
    say pretty(installed(SKILL-PATH, install-skill(:$root))) if $agents === True or $root.add('.claude').d;
    CATCH { when X::IZ4 { note phrase('init.entry-points-not-installed', why => .message) } }
}

#| The commit hook installs itself too, where this is a Git repository:
#| it is what notices a change to what the software promises and asks
#| the person about it there and then.  IZ4_ENFORCE=0 leaves it out.
sub install-commit-hook(IO::Path $path) {
    return if (%*ENV<IZ4_ENFORCE> // '') eq '0';
    return unless git($path, 'rev-parse', '--git-dir')[0] == 0;
    my $state = try install-gate-hook($path, :enforce);
    say $state.defined
        ?? pretty(phrase('init.the-commit-hook-is', state => $state))
        !! phrase('init.the-commit-hook-left-alone', why => $!.message.lines.head);
}
