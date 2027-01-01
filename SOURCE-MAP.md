<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Source map

Where to go to change a thing. Read this before you search the code.
`t/30-source-map.rakutest` keeps it true: every path named here is in the
repo, and every source file in the repo is named here.

## To change...

Keyed by what someone wants to change, in the words they would use.

| To change | Go to | Its tests | Changes with it |
|---|---|---|---|
| what an IZ4 file may hold, and what the parser accepts | `lib/IZ4/Intent/CardGrammar.rakumod`, then `lib/IZ4/Intent/Document.rakumod` | `t/26-cards.rakutest`, `t/01-document.rakutest` | `docs/format.md`, `IZ4-CONFORMANCE.md` |
| what the parser says when a file is wrong | `lib/IZ4/Words/EN/Intent.rakumod` for the words, `lib/IZ4/Intent/Document.rakumod` for when each is said | `t/01-document.rakutest`, `t/26-cards.rakutest` | |
| the foundation's words, or how a file is given them | `lib/IZ4.rakumod` | `t/05-foundation.rakutest` | `docs/foundation.md` |
| how a file's digest is worked out | `lib/IZ4.rakumod` | `t/06-register.rakutest` | the register reads the same rule |
| which changes the gate asks a person about | `lib/IZ4/Gate.rakumod` | `t/14-gate.rakutest`, `t/25-governance.rakutest`, `t/27-bench.rakutest` | `docs/gate.md` |
| what the gate says on screen, or in the commit hook | `lib/IZ4/Words/EN/GateScreen.rakumod` for the words, `lib/IZ4/Command/Gate/Screens.rakumod` for when each is said | `t/14-gate.rakutest`, `t/29-human-first.rakutest` | |
| what `iz4 approve` shows and asks | `lib/IZ4/Command/Approve.rakumod`; its sentences in `lib/IZ4/Words/EN/Approve.rakumod` | `t/23-approve.rakutest` | `docs/gate.md` |
| how a signed approval is made or judged | `lib/IZ4/Gate.rakumod` | `t/14-gate.rakutest`, `t/23-approve.rakutest` | `docs/gate.md` |
| how a promise is questioned as it is written | `lib/IZ4/Intent/Coach.rakumod` | `t/09-coach.rakutest`, `t/invariant-14.rakutest` | |
| what `iz4 add` and `iz4 add from` do, or say | `lib/IZ4/Command/Add.rakumod`; its sentences in `lib/IZ4/Words/EN/Add.rakumod` | `t/02-commands.rakutest`, `t/29-human-first.rakutest` | |
| what the agent is asked for in `iz4 suggest`, and how each draft is shown and edited | the prompt in `lib/IZ4/Words/EN/Core.rakumod` and its reading in `lib/IZ4.rakumod`; the draft card in `lib/IZ4/Command/Suggest/Draft.rakumod`; the walk in `lib/IZ4/Command/Suggest.rakumod` | `t/02-commands.rakutest`, `t/04-cli.rakutest`, `t/invariant-14.rakutest` | |
| what `iz4 init` asks, or says | `lib/IZ4/Command/Init.rakumod`; its sentences in `lib/IZ4/Words/EN/Init.rakumod` | `t/02-commands.rakutest`, `t/24-lifecycle.rakutest` | |
| the status screen | `lib/IZ4/Command/Status/Standing.rakumod`; its sentences in `lib/IZ4/Words/EN/Status.rakumod` | `t/28-status.rakutest` | |
| the mark before an invariant's name | `lib/IZ4/CLI/Marks.rakumod` | `t/28-status.rakutest` | |
| the checklist `iz4 check` prints | `lib/IZ4/Command/Check.rakumod`; its sentences in `lib/IZ4/Words/EN/Check.rakumod` | `t/04-cli.rakutest`, `t/invariant-9.rakutest` | |
| a help screen, or shell completion | `lib/IZ4/CLI/Help.rakumod`; each command's help in `lib/IZ4/Words/EN/Help.rakumod` | `t/22-help.rakutest`, `t/29-human-first.rakutest` | |
| a sentence iz4 says, or iz4 in another language | the part's catalogue under `lib/IZ4/Words/EN/`; a new part or language is a module there and a line in `lib/IZ4/Words/Catalogues.rakumod` | `t/33-words.rakutest` | |
| the words of a starter pack | `lib/IZ4/Intent/Pack.rakumod` | `t/29-human-first.rakutest` | the register's pack pages, which are changed first |
| what an agent is told before it works | `lib/IZ4/Agents/Packet.rakumod` | `t/08-agent.rakutest` | |
| the section iz4 keeps in CLAUDE.md and AGENTS.md, and the skill | `lib/IZ4/Agents/Integrations.rakumod` | `t/08-agent.rakutest` | |
| what a driver is answered (`--json` documents, exit codes) | `lib/IZ4/Agents/Machine.rakumod`, called from `lib/IZ4/Command/Machine.rakumod` | `t/15-machine.rakutest` | `docs/drivers.md` |
| how iz4 finds, installs and calls 321 | `lib/IZ4/Agents/Launcher.rakumod` | `t/13-launcher.rakutest`, `t/16-layering.rakutest` | |
| signed evidence about a promise: the PromiseRef, statements, packs, published schemas | `lib/IZ4/Evidence/PromiseRef.rakumod`, `lib/IZ4/Evidence/Statement.rakumod`, `lib/IZ4/Evidence/Predicates.rakumod`, `lib/IZ4/Evidence/Pack.rakumod`, `lib/IZ4/Evidence/Links.rakumod`, `lib/IZ4/Evidence/Cosign.rakumod`, `lib/IZ4/Evidence/Trust.rakumod`; the commands in `lib/IZ4/Command/Evidence.rakumod` | `t/34-evidence.rakutest` | `docs/evidence.md`; `schemas/attestations/` (run `tools/attestation-schemas`); the SRCPANS exchange contract |
| what is sent to the register | `lib/IZ4/Evidence/Base64.rakumod` | strict base64, as a DSSE envelope carries its payload |
| `lib/IZ4/Evidence/Cosign.rakumod` | the line to Cosign: it signs and checks, told of no service, with the network shut away where bwrap is |
| `lib/IZ4/Evidence/JSON.rakumod` | JSON written byte for byte (what a signature covers) and read strictly (what evidence must be) |
| `lib/IZ4/Evidence/Links.rakumod` | what implements a promise and who relies on it, as a pack shows, with the standing each earns |
| `lib/IZ4/Evidence/Pack.rakumod` | checking an iz4-exchange/1 evidence pack as untrusted, bundle by bundle |
| `lib/IZ4/Evidence/Packing.rakumod` | putting a signed bundle, and the bytes it is about, into a local pack |
| `lib/IZ4/Evidence/Predicates.rakumod` | the fields each neutral predicate must carry, and the check that reads one |
| `lib/IZ4/Evidence/Preview.rakumod` | what sending a pack would send, statement by statement, and to whom each part would be shown |
| `lib/IZ4/Evidence/PromiseRef.rakumod` | the six strings that name one promise exactly |
| `lib/IZ4/Evidence/Schemas.rakumod` | the predicates and the PromiseRef as JSON Schema, from the same tables |
| `lib/IZ4/Evidence/Statement.rakumod` | in-toto Statement v1 builders for the neutral predicates |
| `lib/IZ4/Evidence/Trust.rakumod` | whom a person trusts, and for what: keys, the roles each is given and the names each role covers, until when |
| `lib/IZ4/Register.rakumod` | `t/06-register.rakutest` | the register's report contract |
| how a test is found for an invariant, and the scaffold written for one | `lib/IZ4/Gate/Evidence.rakumod` | `t/12-evidence.rakutest` | |
| how a change is read against the invariants | `lib/IZ4/Gate/Review.rakumod` | `t/10-review.rakutest` | |
| how a command asks, tells or refuses | `lib/IZ4/CLI/Talk.rakumod` | `t/29-human-first.rakutest`, `t/04-cli.rakutest` | |
| the line shown while something slow runs | `lib/IZ4/CLI/Progress.rakumod` | `t/28-status.rakutest` | |
| a time limit, a width, how much is shown before "and N more", a mark or a colour | `lib/IZ4/Settings.rakumod` | `t/28-status.rakutest`, `t/29-human-first.rakutest` | |
| the full screen (`iz4 tui`): what it shows, its choices, its keys | `lib/IZ4/TUI/Draw.rakumod` for the home screen, `lib/IZ4/TUI/Change/` for reading and signing a change, `lib/IZ4/TUI/Asking/` for a new promise, `lib/IZ4/TUI/Choices.rakumod` for 0 to 4, `lib/IZ4/TUI/Session.rakumod` for keys and what each choice does; its sentences in `lib/IZ4/Words/EN/TUI.rakumod` | `t/31-tui.rakutest` | |
| the welcome, or the mark it builds | `lib/IZ4/TUI/Welcome.rakumod`, `lib/IZ4/TUI/Mark.rakumod`; its timings in `lib/IZ4/Settings.rakumod` | `t/31-tui.rakutest` | |
| the demo's story | `lib/IZ4/TUI/Demo.rakumod` | `t/31-tui.rakutest` | |
| the blank row round a screen | `lib/IZ4/CLI/Air.rakumod` | `t/29-human-first.rakutest` | |
| a command's words or options, or to add a command | `lib/IZ4/CLI.rakumod`, and a module under `lib/IZ4/Command/` | `t/04-cli.rakutest`, `t/22-help.rakutest` | `lib/IZ4/CLI/Help.rakumod`, `META6.json`, `t/16-layering.rakutest`, this map |
| how iz4 is installed or upgraded | `install`, `install.ps1`, `lib/IZ4/Command/Upgrade.rakumod` | `t/07-install.rakutest` | `.github/workflows/binaries.yml` |
| the raku.land package | `tools/raku-land` | `t/07-install.rakutest` | `META6.json` |
| a benchmark scenario | `bench/scenarios/`, run by `bench/run.raku` | `t/27-bench.rakutest` | `bench/README.md` |

## Every module

One line each: the one idea it holds. The directories are the parts of
iz4: `Intent/` reads and shapes an IZ4, `Gate/` judges a change against it,
`Agents/` is what iz4 tells and wires for coding agents, `CLI/` is what the
commands share, `Command/` holds one module for each command, and `TUI/` is
the full screen.

| Module | Holds |
|---|---|
| `bin/iz4` | the command: loads `IZ4::CLI` and nothing else |
| `lib/IZ4.rakumod` | the foundation's words, a file's digest, names ever used, the edits that add to or change a file, and iz4's own version and update |
| `lib/IZ4/Agents/Assist.rakumod` | asking an agent for an opinion: suggestions, a review, a test draft |
| `lib/IZ4/Agents/Integrations.rakumod` | the files that point an agent tool at `iz4 agent` |
| `lib/IZ4/Agents/Launcher.rakumod` | 321 under iz4: finding it, installing it, handing it work |
| `lib/IZ4/Agents/Machine.rakumod` | the answers a driver is given, as documents: discover, context, check action, check change, verify, draft |
| `lib/IZ4/Agents/Machine/Words.rakumod` | choosing what a driver is answered: what an agent is told before it works, and the reasons and limits of the check and draft documents; the sentences are in `lib/IZ4/Words/EN/Machine.rakumod` |
| `lib/IZ4/Agents/Packet.rakumod` | the packet an agent is told before it works |
| `lib/IZ4/Agents/Words.rakumod` | choosing what the agent conveniences say: reaching an agent through 321, installing 321, and the instruction files iz4 keeps a section in; the sentences are in `lib/IZ4/Words/EN/Agents.rakumod` |
| `lib/IZ4/CLI.rakumod` | every command iz4 has, and which module carries each out |
| `lib/IZ4/CLI/Air.rakumod` | the blank row above and below what iz4 says on a terminal |
| `lib/IZ4/CLI/Attempt.rakumod` | running a command: a mistake becomes one line and an exit code |
| `lib/IZ4/CLI/Help.rakumod` | every help screen, the nearest command to a slip, and shell completion |
| `lib/IZ4/CLI/Help/Words.rakumod` | choosing every command's help topic, and the help screens' fixed lines; the sentences are in `lib/IZ4/Words/EN/Help.rakumod` |
| `lib/IZ4/CLI/Marks.rakumod` | the mark before each invariant's name |
| `lib/IZ4/CLI/Naming.rakumod` | a promise's name: its domain, its short form, finding the one a person typed |
| `lib/IZ4/CLI/Progress.rakumod` | the one line shown while something slow runs |
| `lib/IZ4/CLI/Repository.rakumod` | the Git repository round an IZ4, and the record of the last run of its tests |
| `lib/IZ4/CLI/Screen.rakumod` | one result said three ways: a screen, records, a document |
| `lib/IZ4/CLI/Talk.rakumod` | asking, telling, the pipeline form, and the one-line refusal |
| `lib/IZ4/CLI/Editor.rakumod` | handing text to the person's own editor (`$VISUAL`, `$EDITOR`, vi) and taking back what they saved |
| `lib/IZ4/CLI/Unseen.rakumod` | the record of exploring changes no person has seen yet |
| `lib/IZ4/CLI/Words.rakumod` | choosing what the shared parts say: naming a promise, running a command, asking a person, finding the repository; the sentences are in `lib/IZ4/Words/EN/CLI.rakumod` |
| `lib/IZ4/Command/Add.rakumod` | `iz4 add`: a promise put in, coached, in one line, or copied from elsewhere |
| `lib/IZ4/Command/Add/Words.rakumod` | choosing what `iz4 add` says; the sentences are in `lib/IZ4/Words/EN/Add.rakumod` |
| `lib/IZ4/Command/Agents.rakumod` | `iz4 agent`: the packet, its entry points, and how strongly a harness is held |
| `lib/IZ4/Command/Agents/Wiring.rakumod` | what is in place here to hold an agent to the IZ4 |
| `lib/IZ4/Command/Agents/Words.rakumod` | choosing what `iz4 agent install` and `iz4 agent status` say; the sentences are in `lib/IZ4/Words/EN/Agent.rakumod` |
| `lib/IZ4/Command/Approve.rakumod` | `iz4 approve`: a person's yes, one question at a time, each with what changed |
| `lib/IZ4/Command/Approve/Words.rakumod` | choosing what `iz4 approve` says and asks; the sentences are in `lib/IZ4/Words/EN/Approve.rakumod` |
| `lib/IZ4/Command/Check.rakumod` | `iz4 check`: file facts as a checklist, each cross with its remedy |
| `lib/IZ4/Command/Check/Words.rakumod` | choosing what `iz4 check` says, each finding as `what: detail`; the sentences are in `lib/IZ4/Words/EN/Check.rakumod` |
| `lib/IZ4/Command/Gate.rakumod` | `iz4 gate`, and the commit hook that asks |
| `lib/IZ4/Command/Gate/Screens.rakumod` | which of its sentences the gate says, and when |
| `lib/IZ4/Command/Gate/Words.rakumod` | choosing the gate's sentences; the sentences are in `lib/IZ4/Words/EN/GateScreen.rakumod` |
| `lib/IZ4/Command/Init.rakumod` | `iz4 init`: the file started in the person's own words |
| `lib/IZ4/Command/Init/Words.rakumod` | choosing what `iz4 init` says and asks; the sentences are in `lib/IZ4/Words/EN/Init.rakumod` |
| `lib/IZ4/Command/Evidence.rakumod` | `iz4 promise inspect`, `iz4 promise statement`, `iz4 promise sign`, `iz4 promise links` and `iz4 evidence verify`: signed evidence, on this machine |
| `lib/IZ4/Command/Evidence/Preview.rakumod` | `iz4 evidence preview`: what would leave, shown before anything does |
| `lib/IZ4/Command/Evidence/Send.rakumod` | `iz4 evidence send`: the preview, a person's yes, then each statement sent, private to the workspace |
| `lib/IZ4/Command/Machine.rakumod` | the commands a driver calls: discover, draft, context, check action, check change, verify, hook |
| `lib/IZ4/Command/Promise.rakumod` | one promise changed: its WHEN, what it protects, established, exploring, withdrawn |
| `lib/IZ4/Command/Promise/Words.rakumod` | choosing what `when`, `protects`, `establish`, `explore` and `withdraw` say; the sentences are in `lib/IZ4/Words/EN/Promise.rakumod` |
| `lib/IZ4/Command/Read.rakumod` | the commands that only read: foundation, invariants, show, log, version |
| `lib/IZ4/Command/Read/Words.rakumod` | choosing what `iz4 foundation`, `iz4 log` and `iz4 diff` say; the sentences are in `lib/IZ4/Words/EN/Read.rakumod` |
| `lib/IZ4/Command/Register.rakumod` | `iz4 register`, `report` and `badge` |
| `lib/IZ4/Command/Register/Words.rakumod` | choosing what `iz4 register`, `iz4 report` and `iz4 badge` say; the sentences are in `lib/IZ4/Words/EN/Register.rakumod` |
| `lib/IZ4/Command/Review.rakumod` | `iz4 review`: a change read against the invariants, for a person to decide |
| `lib/IZ4/Command/Review/Words.rakumod` | choosing what `iz4 review` says; the sentences are in `lib/IZ4/Words/EN/Review.rakumod` |
| `lib/IZ4/Command/Seen.rakumod` | `iz4 seen`: a person looks at the exploring changes nobody has seen |
| `lib/IZ4/Command/Settle.rakumod` | a failing protecting test: which is right, the software or the promise |
| `lib/IZ4/Command/Settle/Words.rakumod` | choosing what is said while a person settles a failing test: the software or the promise; the sentences are in `lib/IZ4/Words/EN/Settle.rakumod` |
| `lib/IZ4/Command/Status.rakumod` | `iz4 status`: the command itself |
| `lib/IZ4/Command/Status/Standing.rakumod` | where an IZ4 stands, found out once and said three ways |
| `lib/IZ4/Command/Status/Words.rakumod` | choosing what `iz4 status` says; the sentences are in `lib/IZ4/Words/EN/Status.rakumod` |
| `lib/IZ4/Command/Suggest.rakumod` | `iz4 suggest`: candidates from an agent's reading, or from a starter pack |
| `lib/IZ4/Command/Suggest/Words.rakumod` | choosing what `iz4 suggest` says, and how each pack is introduced; the sentences are in `lib/IZ4/Words/EN/Suggest.rakumod` |
| `lib/IZ4/Command/Suggest/Draft.rakumod` | a promise an agent drafted, whole: its name, WHEN, ALWAYS and PROTECTS, as the card a person edits |
| `lib/IZ4/Command/TUI.rakumod` | `iz4 tui`, and `iz4` alone at a terminal in a project: the full screen, its demo, and its welcome again |
| `lib/IZ4/Command/Test.rakumod` | `iz4 test`: a test for each invariant that has none |
| `lib/IZ4/Command/Test/Drafts.rakumod` | a test drafted with an agent, shown, and written only on a yes |
| `lib/IZ4/Command/Test/Words.rakumod` | choosing what `iz4 test` says; the sentences are in `lib/IZ4/Words/EN/Test.rakumod` |
| `lib/IZ4/Command/Upgrade.rakumod` | `iz4 upgrade`: iz4, and the 321 it installed, brought up to date |
| `lib/IZ4/Command/Upgrade/Words.rakumod` | choosing what `iz4 upgrade` says; the sentences are in `lib/IZ4/Words/EN/Upgrade.rakumod` |
| `lib/IZ4/Core/Words.rakumod` | choosing what the core says: finding the IZ4, writing to it, naming and withdrawing promises, upgrading iz4, and the prompts an agent is given when it drafts; the sentences are in `lib/IZ4/Words/EN/Core.rakumod` |
| `lib/IZ4/Gate.rakumod` | whether a change alters what the software promises, and whether a signed approval covers it |
| `lib/IZ4/Gate/Evidence.rakumod` | the tests that name an invariant, and a scaffold for one that has none |
| `lib/IZ4/Gate/Review.rakumod` | which invariants a change touches, by their own words |
| `lib/IZ4/Gate/Words.rakumod` | choosing what the gate's document says: each change it finds, how each test went, where an approval stands, the next steps; the sentences are in `lib/IZ4/Words/EN/Gate.rakumod` |
| `lib/IZ4/Git.rakumod` | running git beside a file |
| `lib/IZ4/Intent/CardGrammar.rakumod` | the promise-card form, as a grammar |
| `lib/IZ4/Intent/Coach.rakumod` | the questions that turn a draft into a promise, one at a time |
| `lib/IZ4/Intent/Coach/Words.rakumod` | choosing what the coach asks and says while a person finds a promise; the same questions answer a driver; the sentences are in `lib/IZ4/Words/EN/Coach.rakumod` |
| `lib/IZ4/Intent/Document.rakumod` | one IZ4 file, read: its purpose, people and invariants, and every mistake in it with its line |
| `lib/IZ4/Intent/Pack.rakumod` | the starter packs' words |
| `lib/IZ4/Intent/Words.rakumod` | choosing what the parser says: each problem it finds in an IZ4 with the step that clears it, and why a name cannot be used; the sentences are in `lib/IZ4/Words/EN/Intent.rakumod` |
| `lib/IZ4/Register.rakumod` | what is sent to the register, and how |
| `lib/IZ4/Settings.rakumod` | every number iz4 paces or limits itself by, and the marks and colours it draws |
| `lib/IZ4/TUI/Asking/Conversation.rakumod` | a new promise asked for in the full screen: iz4 add's own coach, run in the background, its questions brought to the screen |
| `lib/IZ4/TUI/Asking/Draw.rakumod` | a new promise drawn: the card's three parts, what was said, the question and the answer being typed |
| `lib/IZ4/TUI/Asking/Words.rakumod` | choosing what the full screen says around a new promise; the sentences are in `lib/IZ4/Words/EN/TUIAsking.rakumod` |
| `lib/IZ4/TUI/Change/Draw.rakumod` | a change of intent drawn while it is read, one item at a time, and the confirm over it |
| `lib/IZ4/TUI/Change/Walk.rakumod` | a staged change read as iz4 approve reads it, walked one item at a time, and the yes recorded as approve records it |
| `lib/IZ4/TUI/Change/Words.rakumod` | choosing what the full screen says while a change is read and signed; the sentences are in `lib/IZ4/Words/EN/TUIChange.rakumod` |
| `lib/IZ4/TUI/Choices.rakumod` | the choices 0 to 4 for what is under the lens, each with its word and what it does |
| `lib/IZ4/TUI/Demo.rakumod` | the demo: a made-up bakery's story, told in five scenes of the home screen |
| `lib/IZ4/TUI/Draw.rakumod` | the home screen drawn from a Home: title, foundation, promises, card, feedback, choices, keys |
| `lib/IZ4/TUI/HandOver.rakumod` | handing the terminal to the editor, a pager or an iz4 command, and taking it back |
| `lib/IZ4/TUI/Home.rakumod` | the home screen's state as plain data: the promises, the lens, the choice, the feedback |
| `lib/IZ4/TUI/Mark.rakumod` | the iz4 mark: four people, heads, arms and legs, around a diamond heart, one diamond a cell from the brand's own proportions, at any size, and which invariant each part stands for |
| `lib/IZ4/TUI/Palette.rakumod` | the full screen's colours, said as this terminal can show them |
| `lib/IZ4/TUI/Reading.rakumod` | a real project read into a Home, and one promise's test run and remembered honestly |
| `lib/IZ4/TUI/Session.rakumod` | one full-screen session: the welcome, the keys, the work in the background, the frames |
| `lib/IZ4/TUI/Term.rakumod` | the terminal: raw keys in through a child it can stop, a canvas of cells out |
| `lib/IZ4/TUI/Welcome.rakumod` | the welcome: the mark grey, sized to the window with space around it, each part lit green as its invariant is named, humans first at the top and binding the heart last, then the brand, as a function of the time |
| `lib/IZ4/TUI/Welcome/Once.rakumod` | the welcome once on a machine: remembered in the state directory, and played on its own the first time `iz4` alone runs at a terminal |
| `lib/IZ4/TUI/Words.rakumod` | choosing what the full screen says; the sentences are in `lib/IZ4/Words/EN/TUI.rakumod` |
| `lib/IZ4/Words.rakumod` | what iz4 says to a person, asked for by a dotted key (`phrase`, `phrases`) and said in their language |
| `lib/IZ4/Words/Catalogues.rakumod` | where each part's words are kept, by language: one line a catalogue, read when its part first speaks |
| `lib/IZ4/Words/Dictionary.rakumod` | the dictionary: a key looked up in the person's place, then language, then English, which has every sentence |
| `lib/IZ4/Words/EN/Add.rakumod` | the sentences of `lib/IZ4/Command/Add/Words.rakumod`, in English, under the key `add.` |
| `lib/IZ4/Words/EN/Agent.rakumod` | the sentences of `lib/IZ4/Command/Agents/Words.rakumod`, in English, under the key `agent.` |
| `lib/IZ4/Words/EN/Agents.rakumod` | the sentences of `lib/IZ4/Agents/Words.rakumod`, in English, under the key `agents.` |
| `lib/IZ4/Words/EN/Approve.rakumod` | the sentences of `lib/IZ4/Command/Approve/Words.rakumod`, in English, under the key `approve.` |
| `lib/IZ4/Words/EN/CLI.rakumod` | the sentences of `lib/IZ4/CLI/Words.rakumod`, in English, under the key `cli.` |
| `lib/IZ4/Words/EN/Check.rakumod` | the sentences of `lib/IZ4/Command/Check/Words.rakumod`, in English, under the key `check.` |
| `lib/IZ4/Words/EN/Coach.rakumod` | the sentences of `lib/IZ4/Intent/Coach/Words.rakumod`, in English, under the key `coach.` |
| `lib/IZ4/Words/EN/Core.rakumod` | the sentences of `lib/IZ4/Core/Words.rakumod`, in English, under the key `core.` |
| `lib/IZ4/Words/EN/Gate.rakumod` | the sentences of `lib/IZ4/Gate/Words.rakumod`, in English, under the key `gate.` |
| `lib/IZ4/Words/EN/GateReview.rakumod` | what `iz4 review` says and asks the agent that reviews a change, in English, under the key `gate-review.` |
| `lib/IZ4/Words/EN/GateScreen.rakumod` | the sentences of `lib/IZ4/Command/Gate/Words.rakumod`, in English, under the key `gate-screen.` |
| `lib/IZ4/Words/EN/Help.rakumod` | the sentences of `lib/IZ4/CLI/Help/Words.rakumod`, in English, under the key `help.` |
| `lib/IZ4/Words/EN/Init.rakumod` | the sentences of `lib/IZ4/Command/Init/Words.rakumod`, in English, under the key `init.` |
| `lib/IZ4/Words/EN/Intent.rakumod` | the sentences of `lib/IZ4/Intent/Words.rakumod`, in English, under the key `intent.` |
| `lib/IZ4/Words/EN/Machine.rakumod` | the sentences of `lib/IZ4/Agents/Machine/Words.rakumod`, in English, under the key `machine.` |
| `lib/IZ4/Words/EN/Promise.rakumod` | the sentences of `lib/IZ4/Command/Promise/Words.rakumod`, in English, under the key `promise.` |
| `lib/IZ4/Words/EN/Read.rakumod` | the sentences of `lib/IZ4/Command/Read/Words.rakumod`, in English, under the key `read.` |
| `lib/IZ4/Words/EN/Evidence.rakumod` | the sentences of `lib/IZ4/Command/Evidence.rakumod`, in English, under the key `evidence.` |
| `lib/IZ4/Words/EN/Register.rakumod` | the sentences of `lib/IZ4/Command/Register/Words.rakumod`, in English, under the key `register.` |
| `lib/IZ4/Words/EN/Review.rakumod` | the sentences of `lib/IZ4/Command/Review/Words.rakumod`, in English, under the key `review.` |
| `lib/IZ4/Words/EN/Seen.rakumod` | what `iz4 seen` says, in English, under the key `seen.` |
| `lib/IZ4/Words/EN/Settle.rakumod` | the sentences of `lib/IZ4/Command/Settle/Words.rakumod`, in English, under the key `settle.` |
| `lib/IZ4/Words/EN/Status.rakumod` | the sentences of `lib/IZ4/Command/Status/Words.rakumod`, in English, under the key `status.` |
| `lib/IZ4/Words/EN/Suggest.rakumod` | the sentences of `lib/IZ4/Command/Suggest/Words.rakumod`, in English, under the key `suggest.` |
| `lib/IZ4/Words/EN/TUI.rakumod` | the sentences of `lib/IZ4/TUI/Words.rakumod`, in English, under the key `tui.` |
| `lib/IZ4/Words/EN/TUIAsking.rakumod` | the sentences of `lib/IZ4/TUI/Asking/Words.rakumod`, in English, under the key `tui-asking.` |
| `lib/IZ4/Words/EN/TUIChange.rakumod` | the sentences of `lib/IZ4/TUI/Change/Words.rakumod`, in English, under the key `tui-change.` |
| `lib/IZ4/Words/EN/Test.rakumod` | the sentences of `lib/IZ4/Command/Test/Words.rakumod`, in English, under the key `test.` |
| `lib/IZ4/Words/EN/Upgrade.rakumod` | the sentences of `lib/IZ4/Command/Upgrade/Words.rakumod`, in English, under the key `upgrade.` |
| `lib/IZ4/Words/Locale.rakumod` | which language a person is spoken to in (`IZ4_LANG`, then the terminal's), and how a number is counted in it |
| `lib/IZ4/Words/Template.rakumod` | a sentence with named slots, and filling them; a value is put in as it is |

## Seams and traps

What reads this repo from outside, and what must not move without telling its reader.

- This checkout is the hook. The `iz4` on this machine's path runs these files, and every session's commit and Stop hooks call it: a parser that will not compile stops them all. A change to `lib/IZ4/Intent/CardGrammar.rakumod` or `lib/IZ4/Intent/Document.rakumod` is tried in a worktree first.
- It has to compile under Rakudo as well as Raku++. The released file is built with Raku++, and raku.land installs the source under Rakudo: check both before shipping.
- 321 reads iz4's machine forms, never a screen: the `--json` documents (`iz4-check/2`, `iz4-discover/3`, `iz4-context/1`, `iz4-draft/2`, `iz4-gate/3`, `iz4-status/1`) and the `--brief` records. `docs/drivers.md` is the contract and `t/15-machine.rakutest` pins it. A field is added, never renamed or moved.
- iz4 calls 321 through `lib/IZ4/Agents/Launcher.rakumod` and nowhere else. `t/16-layering.rakutest` holds that, and puts every module in one layer: a new module is added there and to `META6.json`.
- The register reads the report and the digest: `iz4-report/2` and `iz4-digest/1`, built in `lib/IZ4/Register.rakumod` and `lib/IZ4.rakumod`.
- The SRCPANS project reads the evidence contract: the PromiseRef from `iz4 promise inspect --json` (`iz4-promise-ref/1`), the statement bytes, `iz4-exchange/1` packs and `schemas/attestations/`. `t/34-evidence.rakutest` pins the shared byte test (statement digest `35607404…47a1`). A field is added only by a new predicate version, agreed with them first.
- A starter pack's words are the register's. They are changed there first, then copied into `lib/IZ4/Intent/Pack.rakumod`, never reworded here.
- The foundation's five texts change only by a verified foundation release. `t/05-foundation.rakutest` checks them word for word.
- `t/invariant-5.rakutest`, `t/invariant-6.rakutest`, `t/invariant-9.rakutest`, `t/invariant-10.rakutest`, `t/invariant-11.rakutest`, `t/invariant-13.rakutest` and `t/invariant-14.rakutest` protect this project's own promises: a change to their assertions needs the owner's yes.
- `t/invariant-5.rakutest` reads the core modules by name for network calls. Splitting one of them into a new module means adding the new name there, which is a change to a protecting test.
- A signed approval is kept in Git under `refs/iz4/approvals`, outside every tree, and the record of the last run of the tests is kept in the Git directory. Neither is ever committed.
- `.github/workflows/binaries.yml` builds the released files and `.github/workflows/iz4-gate.yml` is the required check on main. Both pin their own Raku++ version.
- Every file starts with the copyright notice, and `t/32-copyright.rakutest` keeps that true. The protecting tests, IZ4 files, JSON, images and the benchmark's fixture repositories are left as they are.
- `t/lib/IZ4Test.rakumod` is what every test uses to run iz4 away from the person's own home, keys and Git settings.
