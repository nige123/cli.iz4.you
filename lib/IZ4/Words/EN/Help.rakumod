# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Help;

# What iz4 says under the key 'help.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'help.every-day' =>
        'Every day',

    'help.change' =>
        'When intent changes',

    'help.the-logo-line' =>
        '{mark} iz4: what your software is for, who it is for, and what must stay true.',

    'help.more-on-one-command' =>
        'iz4 help COMMAND    more on one command, with an example',

    'help.the-rest' =>
        'iz4 help more       the rest: reading, shaping, agents, the register',

    'help.the-tools-call' =>
        'iz4 help machine    the commands a tool calls',

    'help.for-example' =>
        'For example:',

    'help.help-more-title' =>
        '{mark} iz4 help more: reading, shaping, agents, the register',

    'help.help-machine-title' =>
        '{mark} iz4 help machine: what an environment driver, a hook or a CI job calls',

    'help.highlights' =>
        'Highlights appear only on a terminal: NO_COLOR or IZ4_COLOR=0 turns them off, IZ4_COLOR=1 keeps them; --json is for tools.',

    'help.the-marks-legend' =>
        '{held} held  {promised} promised, nothing shows it yet  {broken} broken  {unknown} not checked',

    'help.has-more-than-one-form' =>
        'iz4 {asked} has more than one form:',

    'help.no-such-command' =>
        'There is no iz4 command \'{asked}\'.{hint}' ~ "\n" ~ '\'iz4 help\' lists the commands.' ~ "\n" ~ '',

    'help.not-given-what-it-needs' =>
        'iz4 {command} was not given what it needs',

    'help.here-is-how' =>
        '{what}. Here is how it is called:',

    # Every command, in the order it is listed.
    'help.help-topics.start-an-iz-here' =>
        'start an IZ4 here',

    # Within help-topics.
    'help.help-topics.iz-init' =>
        'iz4 init',

    # Within help-topics.
    'help.help-topics.drafts-what-this-is' =>
        'Drafts what this is for and who it is for with the agent you already use, and you keep each answer or type your own. It then sets up the commit hook and your agents, and offers to find a first promise. A script gives both answers, and the domain it names promises under: --for-what=... --for-who=... --namespace=your.domain',

    # Within help-topics.
    'help.help-topics.iz-init-2' =>
        'iz4 init',

    # Within help-topics.
    'help.help-topics.find-a-promise-one' =>
        'find a promise, one question at a time',

    # Within help-topics.
    'help.help-topics.iz-add' =>
        'iz4 add',

    # Within help-topics.
    'help.help-topics.iz-add-promise-always' =>
        'iz4 add promise ALWAYS --when=... --protects=... --name=NAME [--established]',

    # Within help-topics.
    'help.help-topics.iz-add-from-source' =>
        'iz4 add from SOURCE [NAME]',

    # Within help-topics.
    'help.help-topics.iz-add-for-what' =>
        'iz4 add for-what TEXT',

    # Within help-topics.
    'help.help-topics.iz-add-for-who' =>
        'iz4 add for-who TEXT',

    # Within help-topics.
    'help.help-topics.alone-it-coaches-you' =>
        'Alone, it coaches you to one promise in three questions, then its name. It is exploring unless --established. from copies one in from another IZ4 (a path) or a pack (saas, sovereignty); with no NAME it lists them.',

    # Within help-topics.
    'help.help-topics.iz-add-promise-charged' =>
        'iz4 add promise \'Charged once.\' --when=\'an order is paid\' --protects="a buyer\'s money" --name=charged-once',

    # Within help-topics.
    'help.help-topics.where-things-stand-the' =>
        'where things stand: the foundation, each invariant, this change',

    # Within help-topics.
    'help.help-topics.iz-status' =>
        'iz4 status',

    # Within help-topics.
    'help.help-topics.iz-status-recheck' =>
        'iz4 status --recheck',

    # Within help-topics.
    'help.help-topics.iz-status-no-checks' =>
        'iz4 status --no-checks',

    # Within help-topics.
    'help.help-topics.iz-status-json' =>
        'iz4 status --json',

    # Within help-topics.
    'help.help-topics.iz-status-brief' =>
        'iz4 status --brief',

    # Within help-topics.
    'help.help-topics.one-screen-the-foundation' =>
        'One screen: the foundation, each invariant with its mark and the share held, what is staged, your agents, the next command. Tests run when the tree changed; --recheck always, --no-checks never. Never claims safety.',

    # Within help-topics.
    'help.help-topics.iz-status-2' =>
        'iz4 status',

    # Within help-topics.
    'help.help-topics.what-is-true-of' =>
        'what is true of the file, and what to do next',

    # Within help-topics.
    'help.help-topics.iz-check' =>
        'iz4 check',

    # Within help-topics.
    'help.help-topics.iz-check-strict' =>
        'iz4 check --strict',

    # Within help-topics.
    'help.help-topics.ticks-what-is-true' =>
        'Ticks what is true, marks what is not, and lists the next steps in order. It fails only on errors; --strict fails on anything marked. It never says the software keeps its invariants: it cannot know.',

    # Within help-topics.
    'help.help-topics.iz-check-2' =>
        'iz4 check',

    # Within help-topics.
    'help.help-topics.read-the-iz-or' =>
        'read the IZ4, or one part of it',

    # Within help-topics.
    'help.help-topics.iz-show' =>
        'iz4 show',

    # Within help-topics.
    'help.help-topics.iz-show-for-what' =>
        'iz4 show for-what | for-who | invariants',

    # Within help-topics.
    'help.help-topics.iz-show-invariant-name' =>
        'iz4 show invariant NAME',

    # Within help-topics.
    'help.help-topics.the-first-part-of' =>
        'The first part of a name will do where only one invariant begins with it. The foundation\'s five are found by name the same way. The mark before a name: a closed green diamond when its test passed at the last iz4 status, an open one for a promise nothing yet shows, a red cross when the test fails, ? when it could not be checked.',

    # Within help-topics.
    'help.help-topics.iz-show-invariant-charged' =>
        'iz4 show invariant charged-once',

    # Within help-topics.
    'help.help-topics.shaping-an-invariant' =>
        'Shaping an invariant',

    # Within help-topics.
    'help.help-topics.a-test-for-each' =>
        'a test for each invariant that has none',

    # Within help-topics.
    'help.help-topics.iz-test' =>
        'iz4 test',

    # Within help-topics.
    'help.help-topics.iz-test-name' =>
        'iz4 test NAME',

    # Within help-topics.
    'help.help-topics.iz-test-list' =>
        'iz4 test list',

    # Within help-topics.
    'help.help-topics.writes-a-test-that' =>
        'Writes a test that fails until you make it real, in your own test language. With an agent on a terminal it drafts a real one for you to approve. list shows the evidence each invariant has.',

    # Within help-topics.
    'help.help-topics.iz-test-list-2' =>
        'iz4 test list',

    # Within help-topics.
    'help.help-topics.does-this-change-alter' =>
        'does this change alter a commitment?',

    # Within help-topics.
    'help.help-topics.iz-gate-staged' =>
        'iz4 gate --staged',

    # Within help-topics.
    'help.help-topics.iz-gate-candidate-rev' =>
        'iz4 gate --candidate=REV --base=REV',

    # Within help-topics.
    'help.help-topics.iz-gate-install' =>
        'iz4 gate install',

    # Within help-topics.
    'help.help-topics.compares-two-trees-the' =>
        'Compares two trees: the IZ4 and the tests that name invariants. It says pass, agreement-required, blocked or unassessed. A pass is one line; --verbose shows the whole comparison. --enforce makes that the exit code. install adds a pre-commit hook.',

    # Within help-topics.
    'help.help-topics.iz-gate-staged-2' =>
        'iz4 gate --staged',

    # Within help-topics.
    'help.help-topics.settle-a-change-to' =>
        'settle a change to what the software promises: a person, never a script',

    # Within help-topics.
    'help.help-topics.iz-approve' =>
        'iz4 approve',

    # Within help-topics.
    'help.help-topics.one-thing-at-a' =>
        'One thing at a time. It shows each change and asks if it is what you mean. Where an invariant no longer holds, it asks which is right, the software or the invariant, and helps with either. It finds your key, signs and sends the approval on. Nothing to look up.',

    # Within help-topics.
    'help.help-topics.iz-approve-2' =>
        'iz4 approve',

    # Within help-topics.
    'help.help-topics.the-promise-is-agreed' =>
        'the promise is agreed: changes to it wait for your yes, failing tests hold',

    # Within help-topics.
    'help.help-topics.iz-establish' =>
        'iz4 establish',

    # Within help-topics.
    'help.help-topics.iz-establish-name' =>
        'iz4 establish NAME',

    # Within help-topics.
    'help.help-topics.writes-on-its-card' =>
        'Writes on its card: CHANGES REQUIRE signed human approval for the exact change; CHECKED WITH linked tests; failures block commit. Alone, it says where every invariant stands. A new invariant starts exploring.',

    # Within help-topics.
    'help.help-topics.iz-establish-charged-once' =>
        'iz4 establish charged-once',

    # Within help-topics.
    'help.help-topics.let-the-invariant-move' =>
        'let the invariant move again: its promise may change while it settles',

    # Within help-topics.
    'help.help-topics.iz-explore-name' =>
        'iz4 explore NAME',

    # Within help-topics.
    'help.help-topics.writes-on-its-card-2' =>
        'Writes on its card: CHANGES REQUIRE no approval; current promise still applies; CHECKED WITH linked tests; failures warn, never block. The promise as written still binds. Lowering is itself a change the gate asks about at commit time.',

    # Within help-topics.
    'help.help-topics.iz-explore-charged-once' =>
        'iz4 explore charged-once',

    # Within help-topics.
    'help.help-topics.shaping-an-invariant-2' =>
        'Shaping an invariant',

    # Within help-topics.
    'help.help-topics.take-an-invariant-out' =>
        'take an invariant out, with its tests',

    # Within help-topics.
    'help.help-topics.iz-withdraw-name' =>
        'iz4 withdraw NAME',

    # Within help-topics.
    'help.help-topics.shows-the-invariant-and' =>
        'Shows the invariant and the tests that exist only for it, asks once, and removes them. Git keeps all of it. The name is retired for good. --keep-tests leaves the tests.',

    # Within help-topics.
    'help.help-topics.iz-withdraw-charged-once' =>
        'iz4 withdraw charged-once',

    # Within help-topics.
    'help.help-topics.shaping-an-invariant-3' =>
        'Shaping an invariant',

    # Within help-topics.
    'help.help-topics.say-whose-what-a' =>
        'say whose what a promise protects: its PROTECTS',

    # Within help-topics.
    'help.help-topics.iz-protects-name-what' =>
        'iz4 protects NAME WHAT',

    # Within help-topics.
    'help.help-topics.what-must-not-be' =>
        'What must not be defeated, as whose what: a noun phrase, never a sentence. --replace changes one already given.',

    # Within help-topics.
    'help.help-topics.iz-protects-charged-once' =>
        'iz4 protects charged-once "a customer\'s money"',

    # Within help-topics.
    'help.help-topics.shaping-an-invariant-4' =>
        'Shaping an invariant',

    # Within help-topics.
    'help.help-topics.say-when-a-promise' =>
        'say when a promise applies: its WHEN',

    # Within help-topics.
    'help.help-topics.iz-when-name-situation' =>
        'iz4 when NAME SITUATION',

    # Within help-topics.
    'help.help-topics.the-situation-the-promise' =>
        'The situation the promise applies in, not who benefits. ALWAYS binds throughout it, and a boundary only counts if ALWAYS says it. Say it in the words you would use out loud.',

    # Within help-topics.
    'help.help-topics.iz-when-private-stays' =>
        'iz4 when private-stays-private \'a private profile can be seen by anyone but its owner\'',

    # Within help-topics.
    'help.help-topics.shaping-an-invariant-5' =>
        'Shaping an invariant',

    # Within help-topics.
    'help.help-topics.ask-an-agent-for' =>
        'ask an agent for a few candidates',

    # Within help-topics.
    'help.help-topics.iz-suggest' =>
        'iz4 suggest',

    # Within help-topics.
    'help.help-topics.iz-suggest-saas' =>
        'iz4 suggest saas',

    # Within help-topics.
    'help.help-topics.iz-suggest-sovereignty' =>
        'iz4 suggest sovereignty',

    # Within help-topics.
    'help.help-topics.it-reads-the-repository' =>
        'It reads the repository and drafts a few promises whole: name, WHEN, ALWAYS and PROTECTS. Add one, edit it in your editor first, or leave it; nothing is added without your yes. saas and sovereignty read out a starter pack instead, with no agent: SaaS Essentials, seven promises for software people pay for, and Human Sovereignty, four for software that puts agents to work.',

    # Within help-topics.
    'help.help-topics.iz-suggest-2' =>
        'iz4 suggest',

    # Within help-topics.
    'help.help-topics.shaping-an-invariant-6' =>
        'Shaping an invariant',

    # Within help-topics.
    'help.help-topics.read-a-change-against' =>
        'read a change against the invariants',

    # Within help-topics.
    'help.help-topics.iz-review' =>
        'iz4 review',

    # Within help-topics.
    'help.help-topics.iz-review-staged' =>
        'iz4 review --staged',

    # Within help-topics.
    'help.help-topics.iz-review-install' =>
        'iz4 review install',

    # Within help-topics.
    'help.help-topics.says-which-invariants-a' =>
        'Says which invariants a change touches, then asks your agent what it makes of it. --offline skips the agent. install adds an advisory pre-push hook.',

    # Within help-topics.
    'help.help-topics.iz-review-staged-2' =>
        'iz4 review --staged',

    # Within help-topics.
    'help.help-topics.the-foundation-and-your' =>
        'the foundation and your own, together',

    # Within help-topics.
    'help.help-topics.iz-invariants' =>
        'iz4 invariants',

    # Within help-topics.
    'help.help-topics.what-a-person-or' =>
        'What a person or an agent should read before a consequential change.',

    # Within help-topics.
    'help.help-topics.iz-invariants-2' =>
        'iz4 invariants',

    # Within help-topics.
    'help.help-topics.the-foundation-every-iz' =>
        'the foundation every IZ4 carries',

    # Within help-topics.
    'help.help-topics.iz-foundation' =>
        'iz4 foundation',

    # Within help-topics.
    'help.help-topics.iz-foundation-restore' =>
        'iz4 foundation restore',

    # Within help-topics.
    'help.help-topics.the-same-words-in' =>
        'The same words in every IZ4, beginning with Invariant Zero. restore writes it back into a file where it is missing, altered or out of date.',

    # Within help-topics.
    'help.help-topics.iz-foundation-restore-2' =>
        'iz4 foundation restore',

    # Within help-topics.
    'help.help-topics.exploring-changes-no-person' =>
        'exploring changes no person has seen yet',

    # Within help-topics.
    'help.help-topics.iz-seen' =>
        'iz4 seen',

    # Within help-topics.
    'help.help-topics.an-exploring-promise-can' =>
        'An exploring promise can change with no approval, so a change waits here until you have read it: the words before, the words now. Seeing records that you know, not that it is agreed, and it never lets through anything the gate would hold.',

    # Within help-topics.
    'help.help-topics.iz-seen-2' =>
        'iz4 seen',

    # Within help-topics.
    'help.help-topics.the-history-of-the' =>
        'the history of the IZ4',

    # Within help-topics.
    'help.help-topics.iz-log' =>
        'iz4 log',

    # Within help-topics.
    'help.help-topics.git-history-of-the' =>
        'Git history of the file.',

    # Within help-topics.
    'help.help-topics.iz-log-2' =>
        'iz4 log',

    # Within help-topics.
    'help.help-topics.what-changed-in-the' =>
        'what changed in the IZ4',

    # Within help-topics.
    'help.help-topics.iz-diff' =>
        'iz4 diff',

    # Within help-topics.
    'help.help-topics.iz-diff-rev' =>
        'iz4 diff REV',

    # Within help-topics.
    'help.help-topics.iz-diff-rev-rev' =>
        'iz4 diff REV REV',

    # Within help-topics.
    'help.help-topics.git-diff-of-the' =>
        'Git diff of the file.',

    # Within help-topics.
    'help.help-topics.iz-diff-head' =>
        'iz4 diff HEAD~1',

    # Within help-topics.
    'help.help-topics.working-with-agents' =>
        'Working with agents',

    # Within help-topics.
    'help.help-topics.what-an-agent-must' =>
        'what an agent must read before it works here',

    # Within help-topics.
    'help.help-topics.iz-agent' =>
        'iz4 agent',

    # Within help-topics.
    'help.help-topics.iz-agent-json' =>
        'iz4 agent --json',

    # Within help-topics.
    'help.help-topics.the-protocol-and-the' =>
        'The protocol and the effective invariants, in one packet.',

    # Within help-topics.
    'help.help-topics.iz-agent-2' =>
        'iz4 agent',

    # Within help-topics.
    'help.help-topics.agent-install' =>
        'agent install',

    # Within help-topics.
    'help.help-topics.working-with-agents-2' =>
        'Working with agents',

    # Within help-topics.
    'help.help-topics.tell-agents-in-this' =>
        'tell agents in this repository about the IZ4',

    # Within help-topics.
    'help.help-topics.iz-agent-install' =>
        'iz4 agent install',

    # Within help-topics.
    'help.help-topics.iz-agent-install-claude' =>
        'iz4 agent install claude skill',

    # Within help-topics.
    'help.help-topics.iz-agent-install-hooks' =>
        'iz4 agent install hooks',

    # Within help-topics.
    'help.help-topics.adds-a-managed-section' =>
        'Adds a managed section to AGENTS.md; claude adds CLAUDE.md, skill the portable skill. hooks asks the driver (321) to wire the harness; --strict asks for everything it can enforce.',

    # Within help-topics.
    'help.help-topics.iz-agent-install-claude-2' =>
        'iz4 agent install claude skill',

    # Within help-topics.
    'help.help-topics.agent-status' =>
        'agent status',

    # Within help-topics.
    'help.help-topics.working-with-agents-3' =>
        'Working with agents',

    # Within help-topics.
    'help.help-topics.what-is-wired-and' =>
        'what is wired, and what each harness enforces',

    # Within help-topics.
    'help.help-topics.iz-agent-status' =>
        'iz4 agent status',

    # Within help-topics.
    'help.help-topics.says-what-is-in' =>
        'Says what is in place and what is not, and never that an agent read or followed anything.',

    # Within help-topics.
    'help.help-topics.iz-agent-status-2' =>
        'iz4 agent status',

    # Within help-topics.
    'help.help-topics.the-register' =>
        'The register',

    # Within help-topics.
    'help.help-topics.connect-this-iz-to' =>
        'connect this IZ4 to iz4.you',

    # Within help-topics.
    'help.help-topics.iz-register' =>
        'iz4 register',

    # Within help-topics.
    'help.help-topics.sign-up-at-iz' =>
        'Sign up at iz4.you first. Once connected, it records a checkpoint of the committed IZ4.',

    # Within help-topics.
    'help.help-topics.iz-register-2' =>
        'iz4 register',

    # Within help-topics.
    'help.help-topics.the-register-2' =>
        'The register',

    # Within help-topics.
    'help.help-topics.send-evidence-to-the' =>
        'send evidence to the register, never the text',

    # Within help-topics.
    'help.help-topics.iz-report' =>
        'iz4 report',

    # Within help-topics.
    'help.help-topics.iz-report-preview' =>
        'iz4 report preview',

    # Within help-topics.
    'help.help-topics.preview-shows-what-would' =>
        'preview shows what would be sent and sends nothing.',

    # Within help-topics.
    'help.help-topics.iz-report-preview-2' =>
        'iz4 report preview',

    # Within help-topics.
    'help.help-topics.the-register-3' =>
        'The register',

    # Within help-topics.
    'help.help-topics.the-card-link-and' =>
        'the card link and badge for your README',

    # Within help-topics.
    'help.help-topics.iz-badge' =>
        'iz4 badge',

    # Within help-topics.
    'help.help-topics.iz-badge-2' =>
        'iz4 badge',

    # Within help-topics.
    'help.help-topics.the-tool' =>
        'The tool',

    # Within help-topics.
    'help.help-topics.the-full-screen-your' =>
        'the full screen: your promises, one at a time',

    # Within help-topics.
    'help.help-topics.iz-tui' =>
        'iz4 tui',

    # Within help-topics.
    'help.help-topics.iz-tui-demo' =>
        'iz4 tui demo',

    # Within help-topics.
    'help.help-topics.iz-tui-welcome' =>
        'iz4 tui welcome',

    # Within help-topics.
    'help.help-topics.your-promises-a-lens' =>
        'Your promises, a lens on one, and 0 to 4 for what to do; 0 is the one Enter does. iz4 alone opens it too, at a terminal in a project. A staged change is read one thing at a time and signed as iz4 approve signs; a new promise is asked for as iz4 add asks. ? shows the keys, Esc leaves. Linux and macOS, 80 by 24 or more.',

    # Within help-topics.
    'help.help-topics.iz-tui-2' =>
        'iz4 tui',

    # Within help-topics.
    'help.help-topics.the-tool-2' =>
        'The tool',

    # Within help-topics.
    'help.help-topics.which-iz-this-is' =>
        'which iz4 this is',

    # Within help-topics.
    'help.help-topics.iz-version' =>
        'iz4 version',

    # Within help-topics.
    'help.help-topics.iz-version-brief' =>
        'iz4 version --brief',

    # Within help-topics.
    'help.help-topics.brief-prints-the-version' =>
        '--brief prints the version alone, for a script.',

    # Within help-topics.
    'help.help-topics.iz-version-2' =>
        'iz4 version',

    # Within help-topics.
    'help.help-topics.the-tool-3' =>
        'The tool',

    # Within help-topics.
    'help.help-topics.tab-completion-for-your' =>
        'tab completion for your shell',

    # Within help-topics.
    'help.help-topics.iz-completion-bash' =>
        'iz4 completion bash',

    # Within help-topics.
    'help.help-topics.iz-completion-zsh' =>
        'iz4 completion zsh',

    # Within help-topics.
    'help.help-topics.iz-completion-fish' =>
        'iz4 completion fish',

    # Within help-topics.
    'help.help-topics.prints-a-completion-script' =>
        'Prints a completion script made from this help, so it always matches the commands. Bash: add  source <(iz4 completion bash)  to ~/.bashrc. Zsh: save it as _iz4 in a directory on your fpath. Fish: save it as ~/.config/fish/completions/iz4.fish.',

    # Within help-topics.
    'help.help-topics.source-iz-completion-bash' =>
        'source <(iz4 completion bash)',

    # Within help-topics.
    'help.help-topics.the-tool-4' =>
        'The tool',

    # Within help-topics.
    'help.help-topics.bring-iz-to-the' =>
        'bring iz4 to the latest version',

    # Within help-topics.
    'help.help-topics.iz-upgrade' =>
        'iz4 upgrade',

    # Within help-topics.
    'help.help-topics.iz-upgrade-check' =>
        'iz4 upgrade check',

    # Within help-topics.
    'help.help-topics.replaces-this-copy-of' =>
        'Replaces this copy of iz4 with the latest published one, and keeps the one it replaced beside it. The file is compared with the sha256 its release publishes: that shows it is whole, not who built it. check only says whether a newer one exists.',

    # Within help-topics.
    'help.help-topics.iz-upgrade-check-2' =>
        'iz4 upgrade check',

    # Within help-topics.
    'help.help-topics.the-tool-5' =>
        'The tool',

    # Within help-topics.
    'help.help-topics.this-help' =>
        'this help',

    # Within help-topics.
    'help.help-topics.iz-help' =>
        'iz4 help',

    # Within help-topics.
    'help.help-topics.iz-help-command' =>
        'iz4 help COMMAND',

    # Within help-topics.
    'help.help-topics.iz-help-more' =>
        'iz4 help more',

    # Within help-topics.
    'help.help-topics.iz-help-machine' =>
        'iz4 help machine',

    # Within help-topics.
    'help.help-topics.iz-help-add' =>
        'iz4 help add',

    # Within help-topics.
    'help.help-topics.for-tools' =>
        'For tools',

    # Within help-topics.
    'help.help-topics.does-an-iz-govern' =>
        'does an IZ4 govern this directory?',

    # Within help-topics.
    'help.help-topics.iz-discover-json' =>
        'iz4 discover --json',

    # Within help-topics.
    'help.help-topics.iz-discover-json-2' =>
        'iz4 discover --json',

    # Within help-topics.
    'help.help-topics.for-tools-2' =>
        'For tools',

    # Within help-topics: signed evidence about one promise.
    'help.help-topics.for-tools-promise' =>
        'For tools',

    'help.help-topics.one-promise-exactly' =>
        'name one promise exactly, and the statement an owner signs for it',

    'help.help-topics.iz-promise-inspect' =>
        'iz4 promise inspect NAME [--json]',

    'help.help-topics.iz-promise-statement' =>
        'iz4 promise statement NAME --revision REVISION [--out FILE]',

    'help.help-topics.iz-promise-sign' =>
        'iz4 promise sign NAME --revision REVISION --key KEY [--out FOLDER]',

    'help.help-topics.iz-promise-links' =>
        'iz4 promise links NAME --pack FOLDER [--trust FILE] [--json]',

    'help.help-topics.promise-statement-more' =>
        'inspect names the promise exactly. statement is its unsigned promise/v1, for the revision you reviewed; sign signs it by Cosign into a local pack once you say yes. links reads a pack. Nothing leaves this machine.',

    'help.help-topics.iz-promise-inspect-example' =>
        'iz4 promise inspect charged-once --json',

    'help.help-topics.for-tools-evidence' =>
        'For tools',

    'help.help-topics.check-an-evidence-pack' =>
        'check an evidence pack here, and send it only when you say so',

    'help.help-topics.iz-evidence-verify' =>
        'iz4 evidence verify FOLDER [--trust FILE] [--json]',

    'help.help-topics.iz-evidence-preview' =>
        'iz4 evidence preview FOLDER [--public THINGS] [--json]',

    'help.help-topics.iz-evidence-send' =>
        'iz4 evidence send FOLDER [--yes] [--json]',

    'help.help-topics.evidence-verify-more' =>
        'verify reads a pack as untrusted: every digest worked out again, every signature checked by Cosign against the keys --trust names (exit 0 verified, 4 not every signature checked, 3 refused). preview says what sending would send, and sends nothing. send shows it, asks for a yes, then sends, private to your workspace.',

    'help.help-topics.iz-evidence-verify-example' =>
        'iz4 evidence verify evidence --json',

    # Within help-topics.
    'help.help-topics.the-three-questions-for' =>
        'the three questions for writing a promise, and a check of an answer',

    # Within help-topics.
    'help.help-topics.iz-draft-questions' =>
        'iz4 draft questions',

    # Within help-topics.
    'help.help-topics.iz-draft-check-when' =>
        'iz4 draft check --when=SITUATION --always=STATE --protects=WHOSE-WHAT',

    # Within help-topics.
    'help.help-topics.json-for-a-page' =>
        'JSON for a page that is not a terminal. It asks questions and never refuses: a person decides. With --name and a file it also says whether the name can be used and what the digest would be.',

    # Within help-topics.
    'help.help-topics.iz-draft-questions-2' =>
        'iz4 draft questions',

    # Within help-topics.
    'help.help-topics.for-tools-3' =>
        'For tools',

    # Within help-topics.
    'help.help-topics.what-to-tell-an' =>
        'what to tell an agent before it works',

    # Within help-topics.
    'help.help-topics.iz-context-json' =>
        'iz4 context --json',

    # Within help-topics.
    'help.help-topics.iz-context-json-2' =>
        'iz4 context --json',

    # Within help-topics.
    'help.help-topics.check-action' =>
        'check action',

    # Within help-topics.
    'help.help-topics.for-tools-4' =>
        'For tools',

    # Within help-topics.
    'help.help-topics.does-one-action-need' =>
        'does one action need a person?',

    # Within help-topics.
    'help.help-topics.iz-check-action-json' =>
        'iz4 check action --json',

    # Within help-topics.
    'help.help-topics.the-action-is-json' =>
        'The action is JSON on standard input: operation, target, parameters.',

    # Within help-topics.
    'help.help-topics.check-change' =>
        'check change',

    # Within help-topics.
    'help.help-topics.for-tools-5' =>
        'For tools',

    # Within help-topics.
    'help.help-topics.does-this-change-alter-2' =>
        'does this change alter a commitment?',

    # Within help-topics.
    'help.help-topics.iz-check-change-worktree' =>
        'iz4 check change --worktree --json',

    # Within help-topics.
    'help.help-topics.iz-check-change-staged' =>
        'iz4 check change --staged --json',

    # Within help-topics.
    'help.help-topics.the-gate-in-the' =>
        'The gate, in the vocabulary a tool reads. --worktree looks at uncommitted work and touches no index.',

    # Within help-topics.
    'help.help-topics.iz-check-change-worktree-2' =>
        'iz4 check change --worktree --json',

    # Within help-topics.
    'help.help-topics.for-tools-6' =>
        'For tools',

    # Within help-topics.
    'help.help-topics.what-can-be-established' =>
        'what can be established about finished work',

    # Within help-topics.
    'help.help-topics.iz-verify-worktree-json' =>
        'iz4 verify --worktree --json',

    # Within help-topics.
    'help.help-topics.iz-verify-worktree-summary' =>
        'iz4 verify --worktree --summary=FILE --json',

    # Within help-topics.
    'help.help-topics.iz-verify-worktree-base' =>
        'iz4 verify --worktree --base=TREE --summary=FILE --json',

    # Within help-topics.
    'help.help-topics.structure-change-and-given' =>
        'Structure, change, and, given the agent\'s last words, its report. Results are pass, warn, block or needs_human. --base=TREE measures the change from the tree the turn began with (evidence.gate.candidate of the last run), not from HEAD, so files already dirty are not the turn\'s. docs/drivers.md',

    # Within help-topics.
    'help.help-topics.iz-verify-worktree-json-2' =>
        'iz4 verify --worktree --json',

    # What a tool reads from each command, under 'iz4 help machine'.
    'help.the-machine-contract.each-answers-with-a' =>
        'Each answers with a document (--json) and an exit code: 0 pass or warn,',

    # Within the-machine-contract().
    'help.the-machine-contract.a-person-must-decide' =>
        '2 a person must decide, 3 blocked, 1 the check could not run.',

    # Within the-machine-contract().
    'help.the-machine-contract.docs-drivers-md-has' =>
        'docs/drivers.md has the contract.',

    # Within the-machine-contract().
    'help.the-machine-contract.pipeline-form-brief-or' =>
        'Pipeline form: --brief, or IZ4_BRIEF=1. One tab-separated record a line,',

    # Within the-machine-contract().
    'help.the-machine-contract.no-title-or-colour' =>
        'no title or colour; a failure is one stderr line and the exit code.',

    # Within the-machine-contract().
    'help.the-machine-contract.iz-status-brief-foundation' =>
        '  iz4 status --brief     foundation STATE / invariant NAME MARK EVIDENCE / next COMMAND',

    # Within the-machine-contract().
    'help.the-machine-contract.iz-check-brief-pass' =>
        '  iz4 check --brief      pass|fail|uncertain WHAT DETAIL / next STEP',

    # Within the-machine-contract().
    'help.the-machine-contract.iz-invariants-brief-foundation' =>
        '  iz4 invariants --brief foundation NAME / promise NAME STANDING',

    # Within the-machine-contract().
    'help.the-machine-contract.iz-show-invariant-name' =>
        '  iz4 show invariant NAME --brief   NAME WHEN ALWAYS PROTECTS',

    # Within the-machine-contract().
    'help.the-machine-contract.iz-log-brief-date' =>
        '  iz4 log --brief        DATE REVISION SUBJECT',

    # Within the-machine-contract().
    'help.the-machine-contract.iz-version-brief-the' =>
        '  iz4 version --brief    the version alone',

    # Within the-machine-contract().
    'help.the-machine-contract.iz-gate-brief-one' =>
        '  iz4 gate --brief       one line when the change passes',

    # Within the-machine-contract().
    'help.the-machine-contract.a-usage-error-asked' =>
        'A usage error asked for with --json answers with schema iz4-error/1.',

    'help.did-you-mean' =>
        ' Did you mean: {commands}?',

    'help.did-not-understand' =>
        'iz4 {command} did not understand {flags}',

;

sub help-in-english(--> Hash) is export { %in-english }
