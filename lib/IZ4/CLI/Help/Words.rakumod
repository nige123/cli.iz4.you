# Copyright Nige Ltd. Author: Nigel Hamilton.
# Choosing every command's help topic, and the help screens' fixed lines:
# which sentence is said, and what goes in it.  The sentences themselves
# are in lib/IZ4/Words/EN/Help.rakumod, each under a key that begins
# 'help.', so they can be read, rewritten and translated as writing.
unit module IZ4::CLI::Help::Words;

use IZ4::Words;

#| A topic: the words that name it, the group it is listed under, one
#| line saying what it is for, how to call it, a few lines more, and one
#| example.
class Topic is export {
    has Str $.name    is required;
    has Str $.group   is required;
    has Str $.summary is required;
    has @.usage;
    has Str $.more = '';
    has Str $.example = '';
}

my sub t(Str $name, Str $group, Str $summary, @usage, Str $more = '', Str $example = '') {
    Topic.new(:$name, :$group, :$summary, :@usage, :$more, :$example);
}

#| Every command, in the order it is listed.
sub help-topics(--> List) is export {
    (
    t('init', phrase('help.every-day'), phrase('help.help-topics.start-an-iz-here'),
      [phrase('help.help-topics.iz-init')],
      phrase('help.help-topics.drafts-what-this-is'),
      phrase('help.help-topics.iz-init-2')),
    t('add', phrase('help.every-day'), phrase('help.help-topics.find-a-promise-one'),
      [phrase('help.help-topics.iz-add'), phrase('help.help-topics.iz-add-promise-always'), phrase('help.help-topics.iz-add-from-source'), phrase('help.help-topics.iz-add-for-what'), phrase('help.help-topics.iz-add-for-who')],
      phrase('help.help-topics.alone-it-coaches-you'),
      phrase('help.help-topics.iz-add-promise-charged')),
    t('status', phrase('help.every-day'), phrase('help.help-topics.where-things-stand-the'),
      [phrase('help.help-topics.iz-status'), phrase('help.help-topics.iz-status-recheck'), phrase('help.help-topics.iz-status-no-checks'), phrase('help.help-topics.iz-status-json'), phrase('help.help-topics.iz-status-brief')],
      phrase('help.help-topics.one-screen-the-foundation'),
      phrase('help.help-topics.iz-status-2')),
    t('check', phrase('help.every-day'), phrase('help.help-topics.what-is-true-of'),
      [phrase('help.help-topics.iz-check'), phrase('help.help-topics.iz-check-strict')],
      phrase('help.help-topics.ticks-what-is-true'),
      phrase('help.help-topics.iz-check-2')),
    t('show', phrase('help.every-day'), phrase('help.help-topics.read-the-iz-or'),
      [phrase('help.help-topics.iz-show'), phrase('help.help-topics.iz-show-for-what'), phrase('help.help-topics.iz-show-invariant-name')],
      phrase('help.help-topics.the-first-part-of'),
      phrase('help.help-topics.iz-show-invariant-charged')),
    t('test', phrase('help.help-topics.shaping-an-invariant'), phrase('help.help-topics.a-test-for-each'),
      [phrase('help.help-topics.iz-test'), phrase('help.help-topics.iz-test-name'), phrase('help.help-topics.iz-test-list')],
      phrase('help.help-topics.writes-a-test-that'),
      phrase('help.help-topics.iz-test-list-2')),

    t('gate', phrase('help.change'), phrase('help.help-topics.does-this-change-alter'),
      [phrase('help.help-topics.iz-gate-staged'), phrase('help.help-topics.iz-gate-candidate-rev'), phrase('help.help-topics.iz-gate-install')],
      phrase('help.help-topics.compares-two-trees-the'),
      phrase('help.help-topics.iz-gate-staged-2')),
    t('approve', phrase('help.change'), phrase('help.help-topics.settle-a-change-to'),
      [phrase('help.help-topics.iz-approve')],
      phrase('help.help-topics.one-thing-at-a'),
      phrase('help.help-topics.iz-approve-2')),
    t('establish', phrase('help.change'), phrase('help.help-topics.the-promise-is-agreed'),
      [phrase('help.help-topics.iz-establish'), phrase('help.help-topics.iz-establish-name')],
      phrase('help.help-topics.writes-on-its-card'),
      phrase('help.help-topics.iz-establish-charged-once')),
    t('explore', phrase('help.change'), phrase('help.help-topics.let-the-invariant-move'),
      [phrase('help.help-topics.iz-explore-name')],
      phrase('help.help-topics.writes-on-its-card-2'),
      phrase('help.help-topics.iz-explore-charged-once')),
    t('withdraw', phrase('help.help-topics.shaping-an-invariant-2'), phrase('help.help-topics.take-an-invariant-out'),
      [phrase('help.help-topics.iz-withdraw-name')],
      phrase('help.help-topics.shows-the-invariant-and'),
      phrase('help.help-topics.iz-withdraw-charged-once')),

    t('protects', phrase('help.help-topics.shaping-an-invariant-3'), phrase('help.help-topics.say-whose-what-a'),
      [phrase('help.help-topics.iz-protects-name-what')],
      phrase('help.help-topics.what-must-not-be'),
      phrase('help.help-topics.iz-protects-charged-once')),
    t('when', phrase('help.help-topics.shaping-an-invariant-4'), phrase('help.help-topics.say-when-a-promise'),
      [phrase('help.help-topics.iz-when-name-situation')],
      phrase('help.help-topics.the-situation-the-promise'),
      phrase('help.help-topics.iz-when-private-stays')),
    t('suggest', phrase('help.help-topics.shaping-an-invariant-5'), phrase('help.help-topics.ask-an-agent-for'),
      [phrase('help.help-topics.iz-suggest'), phrase('help.help-topics.iz-suggest-saas'), phrase('help.help-topics.iz-suggest-sovereignty')],
      phrase('help.help-topics.it-reads-the-repository'),
      phrase('help.help-topics.iz-suggest-2')),
    t('review', phrase('help.help-topics.shaping-an-invariant-6'), phrase('help.help-topics.read-a-change-against'),
      [phrase('help.help-topics.iz-review'), phrase('help.help-topics.iz-review-staged'), phrase('help.help-topics.iz-review-install')],
      phrase('help.help-topics.says-which-invariants-a'),
      phrase('help.help-topics.iz-review-staged-2')),

    t('invariants', 'Reading', phrase('help.help-topics.the-foundation-and-your'),
      [phrase('help.help-topics.iz-invariants')], phrase('help.help-topics.what-a-person-or'), phrase('help.help-topics.iz-invariants-2')),
    t('foundation', 'Reading', phrase('help.help-topics.the-foundation-every-iz'),
      [phrase('help.help-topics.iz-foundation'), phrase('help.help-topics.iz-foundation-restore')],
      phrase('help.help-topics.the-same-words-in'),
      phrase('help.help-topics.iz-foundation-restore-2')),
    t('seen', 'Reading', phrase('help.help-topics.exploring-changes-no-person'),
      [phrase('help.help-topics.iz-seen')],
      phrase('help.help-topics.an-exploring-promise-can'),
      phrase('help.help-topics.iz-seen-2')),
    t('log', 'Reading', phrase('help.help-topics.the-history-of-the'), [phrase('help.help-topics.iz-log')], phrase('help.help-topics.git-history-of-the'), phrase('help.help-topics.iz-log-2')),
    t('diff', 'Reading', phrase('help.help-topics.what-changed-in-the'), [phrase('help.help-topics.iz-diff'), phrase('help.help-topics.iz-diff-rev'), phrase('help.help-topics.iz-diff-rev-rev')], phrase('help.help-topics.git-diff-of-the'), phrase('help.help-topics.iz-diff-head')),

    t('agent', phrase('help.help-topics.working-with-agents'), phrase('help.help-topics.what-an-agent-must'),
      [phrase('help.help-topics.iz-agent'), phrase('help.help-topics.iz-agent-json')], phrase('help.help-topics.the-protocol-and-the'), phrase('help.help-topics.iz-agent-2')),
    t(phrase('help.help-topics.agent-install'), phrase('help.help-topics.working-with-agents-2'), phrase('help.help-topics.tell-agents-in-this'),
      [phrase('help.help-topics.iz-agent-install'), phrase('help.help-topics.iz-agent-install-claude'), phrase('help.help-topics.iz-agent-install-hooks')],
      phrase('help.help-topics.adds-a-managed-section'),
      phrase('help.help-topics.iz-agent-install-claude-2')),
    t(phrase('help.help-topics.agent-status'), phrase('help.help-topics.working-with-agents-3'), phrase('help.help-topics.what-is-wired-and'),
      [phrase('help.help-topics.iz-agent-status')], phrase('help.help-topics.says-what-is-in'), phrase('help.help-topics.iz-agent-status-2')),

    t('register', phrase('help.help-topics.the-register'), phrase('help.help-topics.connect-this-iz-to'),
      [phrase('help.help-topics.iz-register')], phrase('help.help-topics.sign-up-at-iz'), phrase('help.help-topics.iz-register-2')),
    t('report', phrase('help.help-topics.the-register-2'), phrase('help.help-topics.send-evidence-to-the'),
      [phrase('help.help-topics.iz-report'), phrase('help.help-topics.iz-report-preview')], phrase('help.help-topics.preview-shows-what-would'), phrase('help.help-topics.iz-report-preview-2')),
    t('badge', phrase('help.help-topics.the-register-3'), phrase('help.help-topics.the-card-link-and'), [phrase('help.help-topics.iz-badge')], '', phrase('help.help-topics.iz-badge-2')),

    t('tui', phrase('help.help-topics.the-tool'), phrase('help.help-topics.the-full-screen-your'),
      [phrase('help.help-topics.iz-tui'), phrase('help.help-topics.iz-tui-demo'), phrase('help.help-topics.iz-tui-welcome')],
      phrase('help.help-topics.your-promises-a-lens'),
      phrase('help.help-topics.iz-tui-2')),
    t('version', phrase('help.help-topics.the-tool-2'), phrase('help.help-topics.which-iz-this-is'), [phrase('help.help-topics.iz-version'), phrase('help.help-topics.iz-version-brief')], phrase('help.help-topics.brief-prints-the-version'), phrase('help.help-topics.iz-version-2')),
    t('completion', phrase('help.help-topics.the-tool-3'), phrase('help.help-topics.tab-completion-for-your'),
      [phrase('help.help-topics.iz-completion-bash'), phrase('help.help-topics.iz-completion-zsh'), phrase('help.help-topics.iz-completion-fish')],
      phrase('help.help-topics.prints-a-completion-script'),
      phrase('help.help-topics.source-iz-completion-bash')),
    t('upgrade', phrase('help.help-topics.the-tool-4'), phrase('help.help-topics.bring-iz-to-the'),
      [phrase('help.help-topics.iz-upgrade'), phrase('help.help-topics.iz-upgrade-check')], phrase('help.help-topics.replaces-this-copy-of'), phrase('help.help-topics.iz-upgrade-check-2')),
    t('help', phrase('help.help-topics.the-tool-5'), phrase('help.help-topics.this-help'),
      [phrase('help.help-topics.iz-help'), phrase('help.help-topics.iz-help-command'), phrase('help.help-topics.iz-help-more'), phrase('help.help-topics.iz-help-machine')], '', phrase('help.help-topics.iz-help-add')),

    t('discover', phrase('help.help-topics.for-tools'), phrase('help.help-topics.does-an-iz-govern'), [phrase('help.help-topics.iz-discover-json')], '', phrase('help.help-topics.iz-discover-json-2')),
    t('promise', phrase('help.help-topics.for-tools-promise'), phrase('help.help-topics.one-promise-exactly'),
      [phrase('help.help-topics.iz-promise-inspect'), phrase('help.help-topics.iz-promise-statement'), phrase('help.help-topics.iz-promise-sign'), phrase('help.help-topics.iz-promise-links')],
      phrase('help.help-topics.promise-statement-more'),
      phrase('help.help-topics.iz-promise-inspect-example')),
    t('evidence', phrase('help.help-topics.for-tools-evidence'), phrase('help.help-topics.check-an-evidence-pack'),
      [phrase('help.help-topics.iz-evidence-verify'), phrase('help.help-topics.iz-evidence-preview'), phrase('help.help-topics.iz-evidence-send')],
      phrase('help.help-topics.evidence-verify-more'),
      phrase('help.help-topics.iz-evidence-verify-example')),
    t('draft', phrase('help.help-topics.for-tools-2'), phrase('help.help-topics.the-three-questions-for'),
      [phrase('help.help-topics.iz-draft-questions'), phrase('help.help-topics.iz-draft-check-when')],
      phrase('help.help-topics.json-for-a-page'),
      phrase('help.help-topics.iz-draft-questions-2')),
    t('context', phrase('help.help-topics.for-tools-3'), phrase('help.help-topics.what-to-tell-an'), [phrase('help.help-topics.iz-context-json')], '', phrase('help.help-topics.iz-context-json-2')),
    t(phrase('help.help-topics.check-action'), phrase('help.help-topics.for-tools-4'), phrase('help.help-topics.does-one-action-need'),
      [phrase('help.help-topics.iz-check-action-json')], phrase('help.help-topics.the-action-is-json'), "echo '\{\"operation\":\"write\",\"target\":\"IZ4\"\}' | iz4 check action --json"),
    t(phrase('help.help-topics.check-change'), phrase('help.help-topics.for-tools-5'), phrase('help.help-topics.does-this-change-alter-2'),
      [phrase('help.help-topics.iz-check-change-worktree'), phrase('help.help-topics.iz-check-change-staged')], phrase('help.help-topics.the-gate-in-the'), phrase('help.help-topics.iz-check-change-worktree-2')),
    t('verify', phrase('help.help-topics.for-tools-6'), phrase('help.help-topics.what-can-be-established'),
      [phrase('help.help-topics.iz-verify-worktree-json'), phrase('help.help-topics.iz-verify-worktree-summary'), phrase('help.help-topics.iz-verify-worktree-base')], phrase('help.help-topics.structure-change-and-given'), phrase('help.help-topics.iz-verify-worktree-json-2')),
    )
}

# ------------------------------------------------------------ the help screens

#| What a tool reads from each command, under 'iz4 help machine'.
sub the-machine-contract() is export { (
    '',
    phrase('help.the-machine-contract.each-answers-with-a'),
    phrase('help.the-machine-contract.a-person-must-decide'),
    phrase('help.the-machine-contract.docs-drivers-md-has'),
    '',
    phrase('help.the-machine-contract.pipeline-form-brief-or'),
    phrase('help.the-machine-contract.no-title-or-colour'),
    phrase('help.the-machine-contract.iz-status-brief-foundation'),
    phrase('help.the-machine-contract.iz-check-brief-pass'),
    phrase('help.the-machine-contract.iz-invariants-brief-foundation'),
    phrase('help.the-machine-contract.iz-show-invariant-name'),
    phrase('help.the-machine-contract.iz-log-brief-date'),
    phrase('help.the-machine-contract.iz-version-brief-the'),
    phrase('help.the-machine-contract.iz-gate-brief-one'),
    phrase('help.the-machine-contract.a-usage-error-asked'),
) }

# ------------------------------------------------------------ the marks, and a command asked for wrongly

sub did-you-mean(@commands --> Str)          is export { phrase('help.did-you-mean', commands => @commands.join(', ')) }

sub did-not-understand($command, @flags --> Str) is export { phrase('help.did-not-understand', command => $command, flags => @flags.join(', ')) }
