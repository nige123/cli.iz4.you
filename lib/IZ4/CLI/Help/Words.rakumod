# Copyright Nige Ltd. Author: Nigel Hamilton.
# What 'iz4 help' says: every command's topic (the words that name it, the
# group it is listed under, what it is for, how to call it, a little more
# and one example) and the fixed lines of the help screens.  The sentences
# live here, apart from the logic that lays them out:
# lib/IZ4/CLI/Help.rakumod builds the screens and the shell completions.
unit module IZ4::CLI::Help::Words;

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

constant EVERY-DAY is export = 'Every day';
constant CHANGE    is export = 'When intent changes';

#| Every command, in the order it is listed.
sub help-topics(--> List) is export {
    (
    t('init', EVERY-DAY, 'start an IZ4 here',
      ['iz4 init'],
      'Drafts what this is for and who it is for with the agent you already use, and you keep each answer or type your own. It then sets up the commit hook and your agents, and offers to find a first promise. A script gives both answers, and the domain it names promises under: --for-what=... --for-who=... --namespace=your.domain',
      'iz4 init'),
    t('add', EVERY-DAY, 'find a promise, one question at a time',
      ['iz4 add', 'iz4 add promise ALWAYS --when=... --protects=... --name=NAME [--established]', 'iz4 add from SOURCE [NAME]', 'iz4 add for-what TEXT', 'iz4 add for-who TEXT'],
      'Alone, it coaches you to one promise in three questions, then its name. It is exploring unless --established. from copies one in from another IZ4 (a path) or a pack (saas, sovereignty); with no NAME it lists them.',
      "iz4 add promise 'Charged once.' --when='an order is paid' --protects=\"a buyer's money\" --name=charged-once"),
    t('status', EVERY-DAY, 'where things stand: the foundation, each invariant, this change',
      ['iz4 status', 'iz4 status --recheck', 'iz4 status --no-checks', 'iz4 status --json', 'iz4 status --brief'],
      'One screen: the foundation, each invariant with its mark and the share held, what is staged, your agents, the next command. Tests run when the tree changed; --recheck always, --no-checks never. Never claims safety.',
      'iz4 status'),
    t('check', EVERY-DAY, 'what is true of the file, and what to do next',
      ['iz4 check', 'iz4 check --strict'],
      'Ticks what is true, marks what is not, and lists the next steps in order. It fails only on errors; --strict fails on anything marked. It never says the software keeps its invariants: it cannot know.',
      'iz4 check'),
    t('show', EVERY-DAY, 'read the IZ4, or one part of it',
      ['iz4 show', 'iz4 show for-what | for-who | invariants', 'iz4 show invariant NAME'],
      'The first part of a name will do where only one invariant begins with it. The foundation\'s five are found by name the same way. The mark before a name: a closed green diamond when its test passed at the last iz4 status, an open one for a promise nothing yet shows, a red cross when the test fails, ? when it could not be checked.',
      'iz4 show invariant charged-once'),
    t('test', 'Shaping an invariant', 'a test for each invariant that has none',
      ['iz4 test', 'iz4 test NAME', 'iz4 test list'],
      'Writes a test that fails until you make it real, in your own test language. With an agent on a terminal it drafts a real one for you to approve. list shows the evidence each invariant has.',
      'iz4 test list'),

    t('gate', CHANGE, 'does this change alter a commitment?',
      ['iz4 gate --staged', 'iz4 gate --candidate=REV --base=REV', 'iz4 gate install'],
      'Compares two trees: the IZ4 and the tests that name invariants. It says pass, agreement-required, blocked or unassessed. A pass is one line; --verbose shows the whole comparison. --enforce makes that the exit code. install adds a pre-commit hook.',
      'iz4 gate --staged'),
    t('approve', CHANGE, 'settle a change to what the software promises: a person, never a script',
      ['iz4 approve'],
      'One thing at a time. It shows each change and asks if it is what you mean. Where an invariant no longer holds, it asks which is right, the software or the invariant, and helps with either. It finds your key, signs and sends the approval on. Nothing to look up.',
      'iz4 approve'),
    t('establish', CHANGE, 'the promise is agreed: changes to it wait for your yes, failing tests hold',
      ['iz4 establish', 'iz4 establish NAME'],
      'Writes on its card: CHANGES REQUIRE signed human approval for the exact change; CHECKED WITH linked tests; failures block commit. Alone, it says where every invariant stands. A new invariant starts exploring.',
      'iz4 establish charged-once'),
    t('explore', CHANGE, 'let the invariant move again: its promise may change while it settles',
      ['iz4 explore NAME'],
      'Writes on its card: CHANGES REQUIRE no approval; current promise still applies; CHECKED WITH linked tests; failures warn, never block. The promise as written still binds. Lowering is itself a change the gate asks about at commit time.',
      'iz4 explore charged-once'),
    t('withdraw', 'Shaping an invariant', 'take an invariant out, with its tests',
      ['iz4 withdraw NAME'],
      'Shows the invariant and the tests that exist only for it, asks once, and removes them. Git keeps all of it. The name is retired for good. --keep-tests leaves the tests.',
      'iz4 withdraw charged-once'),

    t('protects', 'Shaping an invariant', 'say whose what a promise protects: its PROTECTS',
      ['iz4 protects NAME WHAT'],
      'What must not be defeated, as whose what: a noun phrase, never a sentence. --replace changes one already given.',
      'iz4 protects charged-once "a customer\'s money"'),
    t('when', 'Shaping an invariant', 'say when a promise applies: its WHEN',
      ['iz4 when NAME SITUATION'],
      'The situation the promise applies in, not who benefits. ALWAYS binds throughout it, and a boundary only counts if ALWAYS says it. Say it in the words you would use out loud.',
      "iz4 when private-stays-private 'a private profile can be seen by anyone but its owner'"),
    t('suggest', 'Shaping an invariant', 'ask an agent for a few candidates',
      ['iz4 suggest', 'iz4 suggest saas', 'iz4 suggest sovereignty'],
      'It reads the repository and proposes a few. You decide; nothing is added without your yes. saas and sovereignty read out a starter pack instead, with no agent: SaaS Essentials, seven promises for software people pay for, and Human Sovereignty, four for software that puts agents to work. Ideas to think with, none of them added.',
      'iz4 suggest'),
    t('review', 'Shaping an invariant', 'read a change against the invariants',
      ['iz4 review', 'iz4 review --staged', 'iz4 review install'],
      'Says which invariants a change touches, then asks your agent what it makes of it. --offline skips the agent. install adds an advisory pre-push hook.',
      'iz4 review --staged'),

    t('invariants', 'Reading', 'the foundation and your own, together',
      ['iz4 invariants'], 'What a person or an agent should read before a consequential change.', 'iz4 invariants'),
    t('foundation', 'Reading', 'the foundation every IZ4 carries',
      ['iz4 foundation', 'iz4 foundation restore'],
      'The same words in every IZ4, beginning with Invariant Zero. restore writes it back into a file where it is missing, altered or out of date.',
      'iz4 foundation restore'),
    t('seen', 'Reading', 'exploring changes no person has seen yet',
      ['iz4 seen'],
      'An exploring promise can change with no approval, so a change waits here until you have read it: the words before, the words now. Seeing records that you know, not that it is agreed, and it never lets through anything the gate would hold.',
      'iz4 seen'),
    t('log', 'Reading', 'the history of the IZ4', ['iz4 log'], 'Git history of the file.', 'iz4 log'),
    t('diff', 'Reading', 'what changed in the IZ4', ['iz4 diff', 'iz4 diff REV', 'iz4 diff REV REV'], 'Git diff of the file.', 'iz4 diff HEAD~1'),


    t('agent', 'Working with agents', 'what an agent must read before it works here',
      ['iz4 agent', 'iz4 agent --json'], 'The protocol and the effective invariants, in one packet.', 'iz4 agent'),
    t('agent install', 'Working with agents', 'tell agents in this repository about the IZ4',
      ['iz4 agent install', 'iz4 agent install claude skill', 'iz4 agent install hooks'],
      'Adds a managed section to AGENTS.md; claude adds CLAUDE.md, skill the portable skill. hooks asks the driver (321) to wire the harness; --strict asks for everything it can enforce.',
      'iz4 agent install claude skill'),
    t('agent status', 'Working with agents', 'what is wired, and what each harness enforces',
      ['iz4 agent status'], 'Says what is in place and what is not, and never that an agent read or followed anything.', 'iz4 agent status'),

    t('register', 'The register', 'connect this IZ4 to iz4.you',
      ['iz4 register'], 'Sign up at iz4.you first. Once connected, it records a checkpoint of the committed IZ4.', 'iz4 register'),
    t('report', 'The register', 'send evidence to the register, never the text',
      ['iz4 report', 'iz4 report preview'], 'preview shows what would be sent and sends nothing.', 'iz4 report preview'),
    t('badge', 'The register', 'the card link and badge for your README', ['iz4 badge'], '', 'iz4 badge'),

    t('tui', 'The tool', 'the full screen: your promises, one at a time',
      ['iz4 tui', 'iz4 tui demo', 'iz4 tui welcome'],
      'Your promises, a lens on one, and 0 to 4 for what to do; 0 is the one Enter does. iz4 alone opens it too, at a terminal in a project. A staged change is read one thing at a time and signed as iz4 approve signs; a new promise is asked for as iz4 add asks. ? shows the keys, Esc leaves. Linux and macOS, 80 by 24 or more.',
      'iz4 tui'),
    t('version', 'The tool', 'which iz4 this is', ['iz4 version', 'iz4 version --brief'], '--brief prints the version alone, for a script.', 'iz4 version'),
    t('completion', 'The tool', 'tab completion for your shell',
      ['iz4 completion bash', 'iz4 completion zsh', 'iz4 completion fish'],
      'Prints a completion script made from this help, so it always matches the commands. Bash: add  source <(iz4 completion bash)  to ~/.bashrc. Zsh: save it as _iz4 in a directory on your fpath. Fish: save it as ~/.config/fish/completions/iz4.fish.',
      'source <(iz4 completion bash)'),
    t('upgrade', 'The tool', 'bring iz4 to the latest version',
      ['iz4 upgrade', 'iz4 upgrade check'], 'Replaces this copy of iz4 with the latest published one, and keeps the one it replaced beside it. The file is compared with the sha256 its release publishes: that shows it is whole, not who built it. check only says whether a newer one exists.', 'iz4 upgrade check'),
    t('help', 'The tool', 'this help',
      ['iz4 help', 'iz4 help COMMAND', 'iz4 help more', 'iz4 help machine'], '', 'iz4 help add'),

    t('discover', 'For tools', 'does an IZ4 govern this directory?', ['iz4 discover --json'], '', 'iz4 discover --json'),
    t('draft', 'For tools', 'the three questions for writing a promise, and a check of an answer',
      ['iz4 draft questions', 'iz4 draft check --when=SITUATION --always=STATE --protects=WHOSE-WHAT'],
      'JSON for a page that is not a terminal. It asks questions and never refuses: a person decides. With --name and a file it also says whether the name can be used and what the digest would be.',
      'iz4 draft questions'),
    t('context', 'For tools', 'what to tell an agent before it works', ['iz4 context --json'], '', 'iz4 context --json'),
    t('check action', 'For tools', 'does one action need a person?',
      ['iz4 check action --json'], 'The action is JSON on standard input: operation, target, parameters.', "echo '\{\"operation\":\"write\",\"target\":\"IZ4\"\}' | iz4 check action --json"),
    t('check change', 'For tools', 'does this change alter a commitment?',
      ['iz4 check change --worktree --json', 'iz4 check change --staged --json'], 'The gate, in the vocabulary a tool reads. --worktree looks at uncommitted work and touches no index.', 'iz4 check change --worktree --json'),
    t('verify', 'For tools', 'what can be established about finished work',
      ['iz4 verify --worktree --json', 'iz4 verify --worktree --summary=FILE --json', 'iz4 verify --worktree --base=TREE --summary=FILE --json'], 'Structure, change, and, given the agent\'s last words, its report. Results are pass, warn, block or needs_human. --base=TREE measures the change from the tree the turn began with (evidence.gate.candidate of the last run), not from HEAD, so files already dirty are not the turn\'s. docs/drivers.md', 'iz4 verify --worktree --json'),
    t('hook', 'For tools', 'what wiring made by an earlier iz4 still calls',
      ['iz4 hook EVENT'],
      'EVENT is session-start, pre-edit or stop. Reads the harness event as JSON, prints text for the model, and refuses with exit 2 and a reason. Kept so earlier wiring keeps working; the driver (321) wires harnesses now.',
      'iz4 hook EVENT < event.json'),
    )
}

# ------------------------------------------------------------ the help screens

sub the-logo-line(Str $mark --> Str) is export { "$mark iz4: what your software is for, who it is for, and what must stay true." }

constant MORE-ON-ONE-COMMAND is export = 'iz4 help COMMAND    more on one command, with an example';
constant THE-REST            is export = 'iz4 help more       the rest: reading, shaping, agents, the register';
constant THE-TOOLS-CALL      is export = 'iz4 help machine    the commands a tool calls';
constant FOR-EXAMPLE         is export = 'For example:';

sub help-more-title(Str $mark --> Str)    is export { "$mark iz4 help more: reading, shaping, agents, the register" }
sub help-machine-title(Str $mark --> Str) is export { "$mark iz4 help machine: what an environment driver, a hook or a CI job calls" }

constant HIGHLIGHTS is export =
    'Highlights appear only on a terminal: NO_COLOR or IZ4_COLOR=0 turns them off, IZ4_COLOR=1 keeps them; --json is for tools.';

#| What a tool reads from each command, under 'iz4 help machine'.
constant THE-MACHINE-CONTRACT is export = (
    '',
    'Each answers with a document (--json) and an exit code: 0 pass or warn,',
    '2 a person must decide, 3 blocked, 1 the check could not run.',
    'docs/drivers.md has the contract.',
    '',
    'Pipeline form: --brief, or IZ4_BRIEF=1. One tab-separated record a line,',
    'no title or colour; a failure is one stderr line and the exit code.',
    '  iz4 status --brief     foundation STATE / invariant NAME MARK EVIDENCE / next COMMAND',
    '  iz4 check --brief      pass|fail|uncertain WHAT DETAIL / next STEP',
    '  iz4 invariants --brief foundation NAME / promise NAME STANDING',
    '  iz4 show invariant NAME --brief   NAME WHEN ALWAYS PROTECTS',
    '  iz4 log --brief        DATE REVISION SUBJECT',
    '  iz4 version --brief    the version alone',
    '  iz4 gate --brief       one line when the change passes',
    'A usage error asked for with --json answers with schema iz4-error/1.',
);

# ------------------------------------------------------------ the marks, and a command asked for wrongly

sub the-marks-legend($held, $promised, $broken, $unknown --> Str) is export {
    "$held held  $promised promised, nothing shows it yet  $broken broken  $unknown not checked";
}

sub has-more-than-one-form($asked --> Str) is export { "iz4 $asked has more than one form:" }
sub did-you-mean(@commands --> Str)          is export { " Did you mean: {@commands.join(', ')}?" }

constant UPDATE-IS-NOW   is export = "'iz4 update' is now: iz4 upgrade\n";
constant NO-MORE-MIGRATE is export = "iz4 no longer moves a file between forms: iz4 0.37.0 is the last that does.\n";

sub no-such-command($asked, $hint --> Str) is export { "There is no iz4 command '$asked'.$hint\n'iz4 help' lists the commands.\n" }

sub did-not-understand($command, @flags --> Str) is export { "iz4 $command did not understand {@flags.join(', ')}" }
sub not-given-what-it-needs($command --> Str)    is export { "iz4 $command was not given what it needs" }
sub here-is-how($what --> Str)                   is export { "$what. Here is how it is called:" }
