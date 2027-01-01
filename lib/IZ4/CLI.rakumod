# Copyright Nige Ltd. Author: Nigel Hamilton.
# The iz4 command line: every command it has, and where each is carried
# out.  A command's words and options are here; what it does is in the
# module named for it.  bin/iz4 only loads this.
unit module IZ4::CLI;

use IZ4::Settings;
use IZ4::Register;
use IZ4::CLI::Help;
use IZ4::CLI::Help::Words;
use IZ4::CLI::Air;
use IZ4::CLI::Attempt;
use IZ4::Command::Init;
use IZ4::Command::Add;
use IZ4::Command::Promise;
use IZ4::Command::Read;
use IZ4::Command::Status;
use IZ4::Command::Check;
use IZ4::Command::Test;
use IZ4::Command::Review;
use IZ4::Command::Suggest;
use IZ4::Command::Upgrade;
use IZ4::Command::Agents;
use IZ4::Command::Register;
use IZ4::Command::Machine;
use IZ4::Command::Evidence;
use IZ4::Command::Evidence::Preview;
use IZ4::Command::Evidence::Send;
use IZ4::Command::Seen;
use IZ4::Command::Gate;
use IZ4::Command::Approve;
use IZ4::Command::TUI;
use IZ4::Words;

#| Called once by bin/iz4 before a command runs.
sub cli-start() is export { open-with-air() }

proto MAIN(|) is export {*}

#| What is shown when a command line is not understood, or --help is
#| given.  Short on purpose: the command's own help when it names one,
#| and otherwise the first screen.
sub USAGE() is export {
    my @words = @*ARGS.grep({ !.starts-with('-') });
    my $topic = the-command-named(@words);
    if @*ARGS.grep('--help' | '-h' | '-?') {
        print $topic.defined ?? help-topic($topic) !! help-index();
        return;
    }
    my $json = so @*ARGS.grep('--json');
    return say-how-it-is-called($topic, :$json) if $topic.defined;
    return print help-index() unless @words;

    my $text = help-for([@words[0]], :command)[0];
    return usage-as-json($text.lines.head, 'iz4 help') if $json;
    note $text;
}

#| The longest leading run of words that names a command: two, else one.
sub the-command-named(@words) {
    for (2, 1) -> $n {
        next unless @words >= $n;
        my $topic = topic(@words.head($n).join(' '));
        return $topic if $topic.defined;
    }
    Nil;
}

#| A command we know, called in a way we do not.  The flags its help never
#| mentions are named, since they are what it did not understand.
sub say-how-it-is-called($topic, Bool :$json) {
    my $usage = $topic.usage.join(' ');
    my @odd = @*ARGS.grep(*.starts-with('-')).map({ .subst(/ '=' .* /, '') })
                    .grep({ $_ ne '--json' && !$usage.contains(.subst(/ ^ '--' ['/' | 'no-'] /, '--')) });
    my $what = @odd ?? did-not-understand($topic.name, @odd) !! phrase('help.not-given-what-it-needs', command => $topic.name);
    return usage-as-json($what, "iz4 help {$topic.name}") if $json;
    note phrase('help.here-is-how', what => $what);
    note help-topic($topic).trim-trailing;
}

#| A program that asked for JSON gets JSON, failure included.
sub usage-as-json(Str $message, Str $next) {
    say json-encode(%( schema  => 'iz4-error/1',
                       outcome => 'usage',
                       error   => %( code => 'usage', message => $message, next => $next ) ));
}

#| 'iz4' alone, at a terminal in a project: the full screen, as 'iz4 tui'.
#| Anywhere else (no IZ4 here, a pipe, an agent), the help's first screen,
#| after the welcome the first time at a terminal.  'iz4 help': that first
#| screen always.  'iz4 help add': one command.  'iz4 help more': the rest.
multi MAIN() {
    return attempt { tui-command() } if the-full-screen-fits-here();
    welcome-the-first-time-here();
    print pretty(help-index());
    exit 0;
}
multi MAIN('help', *@words) {
    my ($text, $known) = help-for(@words);
    if $known { print pretty($text); exit 0 }
    note $text;
    exit 1;
}
multi MAIN(Bool :h($h)!) { print pretty(help-index()); exit 0 }
# people type this out of habit; it is the same as 'iz4 version'
multi MAIN(Bool :$version!) { MAIN('version') }
multi MAIN('init', Str :$for-what, Str :$for-who, Str :$namespace, Bool :$agent, Bool :$agents) {
    attempt :intent, { init-command(:$for-what, :$for-who, :$namespace, :$agent, :$agents) }
}
multi MAIN('add', 'from', Str $source, Str $which?, Str :$name, Str :$namespace, Str :$file, Bool :$json = False, Bool :$brief = False) {
    attempt :intent, { add-from-command($source, $which, :$name, :$namespace, :$file, :$json, :$brief) }
}
multi MAIN('add', Str $kind?, Str $text?, Str :$file, Str :$name, Str :$namespace,
           Str :$when, Str :$protects, Bool :$replace = False, Bool :$force = False, Bool :$established = False) {
    attempt :intent, { add-command($kind, $text, :$file, :$name, :$namespace, :$when, :$protects, :$replace, :$force, :$established) }
}
multi MAIN('protects', Str $which?, Str $text?, Str :$file, Bool :$replace = False) {
    attempt :intent, { protects-command($which, $text, :$file, :$replace) }
}
multi MAIN('withdraw', Str $which, Str :$file, Bool :$force = False, Bool :$keep-tests = False) {
    attempt :intent, { withdraw-command($which, :$file, :$force, :$keep-tests) }
}
multi MAIN('establish', Str $which?, Str :$file) { attempt :intent, { governance-command('established', $which, $file) } }
multi MAIN('explore',   Str $which?, Str :$file) { attempt :intent, { governance-command('exploring',   $which, $file) } }
# ------------------------------------------------------------ words for actions
#
# An action is a word.  Each of these is the same command as the flag
# beside it, which still works: hooks and scripts written before call it.

multi MAIN('foundation', 'restore', Str $file?) { MAIN('foundation', |($file // Empty), :restore) }
multi MAIN('test', 'list', Str :$file) { MAIN('test', :list, |(:$file if $file.defined)) }
multi MAIN('upgrade', 'check') { MAIN('upgrade', :check) }
multi MAIN('report', 'preview', Str :$file, Str :$release, Str :$run-id, Bool :$json = False) {
    MAIN('report', :dry-run, :$json, |(:$file if $file.defined), |(:$release if $release.defined), |(:$run-id if $run-id.defined));
}
multi MAIN('gate', 'install', Bool :$enforce = False, Bool :$force = False, Str :$file) {
    MAIN('gate', :install-hook, :$enforce, :$force, |(:$file if $file.defined));
}
multi MAIN('review', 'install', Bool :$force = False, Str :$file) {
    MAIN('review', :install-hook, :$force, |(:$file if $file.defined));
}
#| 'iz4 agent install claude skill hooks': what to install, as words.
multi MAIN('agent', 'install', *@what where { .elems > 0 }, Bool :$strict = False, Str :$file) {
    my @known = <claude skill hooks>;
    my @bad = @what.grep({ $_ ne any(@known) });
    if @bad { note phrase('cli.usage-as-json.iz-agent-install-takes', known => @known.join(', '), bad => @bad[0]); note help-topic(topic('agent install')).trim-trailing; exit 1 }
    MAIN('agent', 'install', :claude(so @what.grep('claude')), :skill(so @what.grep('skill')),
         |(:hooks if @what.grep('hooks')), :$strict, |(:$file if $file.defined));
}
multi MAIN('foundation', Str $file?, Bool :$restore = False) { attempt { foundation-command($file, :$restore) } }
multi MAIN('status', Bool :$json = False, Bool :$checks is copy = True, Bool :$no-checks = False, Bool :$recheck = False, Int :$timeout = CHECK-TIMEOUT,
           Str :$check-cmd = %*ENV<IZ4_CHECK_CMD> // Str, Str :$file, Bool :brief($brief-flag) = False) {
    attempt { status-command(:$json, :$checks, :$no-checks, :$recheck, :$timeout, :$check-cmd, :$file, :brief($brief-flag)) }
}
multi MAIN('invariants', Str $file?, Bool :brief($brief-flag) = False) {
    attempt { invariants-command($file, :brief($brief-flag)) }
}
multi MAIN('show', 'invariant', Str $which, Str :$file, Bool :brief($brief-flag) = False) {
    attempt { show-invariant-command($which, :$file, :brief($brief-flag)) }
}
multi MAIN('show', Str $a?, Str $b?, Bool :brief($brief-flag) = False) {
    attempt { show-command($a, $b, :brief($brief-flag)) }
}
multi MAIN('check', Str $file?, Bool :$strict = False, Bool :brief($brief-flag) = False) {
    attempt { check-command($file, :$strict, :brief($brief-flag)) }
}
multi MAIN('test', *@which, Str :$file, Str :$lang, Bool :$list = False, Bool :$draft = True) {
    attempt { test-command(|@which, :$file, :$lang, :$list, :$draft) }
}
multi MAIN('when', Str $which, Str $text, Str :$file) { attempt :intent, { when-command($which, $text, :$file) } }
multi MAIN('review', *@range, Str :$file, Bool :$staged = False, Bool :$for-push = False,
           Bool :$offline = False, Bool :$strict = False, Bool :$install-hook = False, Bool :$force = False) {
    attempt { review-command(|@range, :$file, :$staged, :$for-push, :$offline, :$strict, :$install-hook, :$force) }
}
multi MAIN('suggest', Str :$file) { attempt { suggest-command(:$file) } }
multi MAIN('suggest', 'saas', Bool :$json = False, Bool :$brief = False, Str :$file) {
    attempt { suggest-saas-command(:$json, :$brief, :$file) }
}
multi MAIN('suggest', 'sovereignty', Bool :$json = False, Bool :$brief = False, Str :$file) {
    attempt { suggest-sovereignty-command(:$json, :$brief, :$file) }
}
multi MAIN('log', Str $file?, Bool :brief($brief-flag) = False) { attempt { log-command($file, :brief($brief-flag)) } }
multi MAIN('diff', *@args) { attempt { diff-command(|@args) } }
multi MAIN('version', Bool :brief($brief-flag) = False) { version-command(:brief($brief-flag)) }
multi MAIN('tui', Str :$file)              { attempt { tui-command(:$file) } }
multi MAIN('tui', 'demo')                  { attempt { tui-command(:demo) } }
multi MAIN('tui', 'welcome', Str :$file)   { attempt { tui-command(:$file, :welcome) } }
multi MAIN('completion', Str $shell) { attempt { completion-command($shell) } }
multi MAIN('upgrade', Bool :$check = False) { attempt { upgrade-command(:$check) } }
multi MAIN('agent', Bool :$json = False, Str :$file) { attempt { agent-command(:$json, :$file) } }
multi MAIN('agent', 'install', Bool :$claude = False, Bool :$skill = False, Bool :$hooks,
           Bool :$strict = False, Str :$file) {
    attempt { agent-install-command(:$claude, :$skill, :$hooks, :$strict, :$file) }
}
multi MAIN('agent', 'status', Bool :$json = False, Bool :$strict = False, Str :$file) {
    attempt { agent-status-command(:$json, :$strict, :$file) }
}
multi MAIN('register', Str :$url, Str :$token, Str :$file,
           Bool :$github = False, Bool :$force = False) {
    attempt { register-command(:$url, :$token, :$file, :$github, :$force) }
}
multi MAIN('promise', 'inspect', Str $which, Str :$file, Bool :$json = False) { attempt { promise-inspect-command($which, :$file, :$json) } }
multi MAIN('promise', 'statement', Str $which, Str :$revision, Str :$out, Str :$file) { attempt { promise-statement-command($which, :$revision, :$out, :$file) } }
multi MAIN('promise', 'links', Str $which, Str :$pack!, Str :$revision, Str :$trust, Str :$file, Bool :$json = False) { attempt { promise-links-command($which, :$pack, :$revision, :$trust, :$file, :$json) } }
multi MAIN('promise', 'sign', Str $which, Str :$revision, Str :$key, Str :$out = 'evidence', Str :$file, Bool :$yes = False) { attempt { promise-sign-command($which, :$revision, :$key, :$out, :$file, :$yes) } }
multi MAIN('evidence', 'preview', Str $dir, Str :$public = '', Bool :$json = False) { attempt { evidence-preview-command($dir, :$public, :$json) } }
multi MAIN('evidence', 'send', Str $dir, Bool :$yes = False, Str :$file, Bool :$json = False) { attempt { evidence-send-command($dir, :$yes, :$file, :$json) } }
multi MAIN('evidence', 'verify', Str $dir, Str :$trust, Bool :$offline = True, Bool :$json = False) { attempt { evidence-verify-command($dir, :$trust, :$json) } }
multi MAIN('discover', Bool :$json = False, Str :$dir) { attempt { discover-command(:$json, :$dir) } }
multi MAIN('draft', 'questions') { attempt { draft-questions-command() } }
multi MAIN('draft', 'check', Str :$when = '', Str :$always = '', Str :$protects = '', Str :$name, Str :$file) {
    attempt { draft-check-command(:$when, :$always, :$protects, :$name, :$file) }
}
multi MAIN('context', Bool :$json = False, Str :$file) { attempt { context-command(:$json, :$file) } }
multi MAIN('check', 'action', Bool :$json = False, Str :$action, Str :$dir) {
    attempt { check-action-command(:$json, :$action, :$dir) }
}
multi MAIN('check', 'change', Bool :$staged = False, Bool :$worktree = False, Str :$base, Str :$candidate, Bool :$json = False,
           Bool :$checks = True, Int :$timeout = CHECK-TIMEOUT, Str :$check-cmd = %*ENV<IZ4_CHECK_CMD> // Str,
           Str :$approval, Str :$approvers = %*ENV<IZ4_APPROVERS> // Str, Str :$file) {
    attempt { check-change-command(:$staged, :$worktree, :$base, :$candidate, :$json, :$checks, :$timeout, :$check-cmd, :$approval, :$approvers, :$file) }
}
multi MAIN('verify', Bool :$staged = False, Bool :$worktree = False, Str :$base, Str :$candidate, Str :$summary,
           Bool :$json = False, Bool :$checks = True, Int :$timeout = CHECK-TIMEOUT, Str :$check-cmd = %*ENV<IZ4_CHECK_CMD> // Str,
           Str :$approval, Str :$approvers = %*ENV<IZ4_APPROVERS> // Str, Str :$file) {
    attempt { verify-command(:$staged, :$worktree, :$base, :$candidate, :$summary, :$json, :$checks, :$timeout, :$check-cmd, :$approval, :$approvers, :$file) }
}
multi MAIN('seen', Bool :$json = False, Str :$file) { attempt { seen-command(:$json, :$file) } }
multi MAIN('gate', Bool :$install-hook!, Bool :$enforce = False, Bool :$force = False, Str :$file) {
    attempt { gate-install-command(:$enforce, :$force, :$file) }
}
multi MAIN('gate', Str :$base, Str :$candidate, Bool :$staged = False, Bool :$enforce = False, Bool :$json = False,
           Bool :$checks = True, Int :$timeout = CHECK-TIMEOUT, Str :$check-cmd = %*ENV<IZ4_CHECK_CMD> // Str,
           Str :$approval, Str :$approvers = %*ENV<IZ4_APPROVERS> // Str, Str :$file, Bool :$brief = False, Bool :$ask = False, Bool :$verbose = False) {
    attempt { gate-command(:$base, :$candidate, :$enforce, :$json, :$checks, :$timeout, :$check-cmd, :$approval, :$approvers, :$file, :$brief, :$ask, :$verbose) }
}
multi MAIN('approve', Str :$base, Str :$candidate, Bool :$staged = False, Str :$sign, Str :$by, Str :$out, Str :$note = '', Str :$file) {
    attempt :intent, { approve-command(:$base, :$candidate, :$sign, :$by, :$out, :$note, :$file) }
}
multi MAIN('badge', Str :$file) { attempt { badge-command(:$file) } }
multi MAIN('report', Str :$file, Str :$release, Str :$run-id,
           Bool :$dry-run = False, Bool :$strict = False, Bool :$json = False) {
    attempt { report-command(:$file, :$release, :$run-id, :$dry-run, :$strict, :$json) }
}
