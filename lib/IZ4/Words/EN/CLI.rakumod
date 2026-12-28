# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::CLI;

# What iz4 says under the key 'cli.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'cli.names-your-domain' =>
        'the first line of {file} names your domain: IZ4 your.domain',

    'cli.cannot-be-a-namespace' =>
        '\'{ns}\' cannot be a namespace: {why}',

    'cli.the-editor-failed' =>
        'note: {editor} did not finish cleanly, so the draft is as it was. $VISUAL or $EDITOR names your editor.',

    'cli.outside-the-namespace' =>
        'note: {name} is outside this project\'s namespace ({known}); taken as the whole name',

    'cli.a-name-is-needed' =>
        'an invariant needs a name: --name=a-few-words (lower case, joined by hyphens), which is how people and tools will refer to it',

    'cli.no-name-given' =>
        'no name given',

    'cli.a-name-like' =>
        'A name, like owner-adjusted.',

    'cli.that-name-cannot-be-used' =>
        '\'{answer}\' cannot be used: {why}',

    'cli.no-promise-named' =>
        'no promise of this project is named \'{which}\'',

    'cli.enforcement-inactive' =>
        'The IZ4 intent is recorded, but harness enforcement is currently inactive.',

    'cli.could-not-activate' =>
        '321 {version} could not activate enforcement ({why}).',

    'cli.no-harness-here' =>
        'enforcement: 321 {version} found no agent harness here, so there is nothing to wire.',

    'cli.as-wired-and-read-back' =>
        'enforcement, as 321 {version} wired it and read it back:',

    'cli.driver-installed-for-enforcement' =>
        '321 {version} installed at {path}: the environment driver iz4 uses to activate enforcement.',

    'cli.driver-updated-from' =>
        '321 updated from {from} to {version} at {path}.',

    'cli.two-machine-forms' =>
        'iz4: --json and --brief are two machine forms: choose one',

    'cli.one-plain-sentence' =>
        'One plain sentence is plenty.',

    'cli.no-answer' =>
        '{what}: no answer',

    'cli.not-the-root-iz4' =>
        'the gate works on a repository root IZ4; {file} is not named {root-name}',

    'cli.not-in-git' =>
        'not in a Git repository; the gate compares Git trees',

    'cli.not-at-the-root' =>
        '{file} is not at the repository root ({root})',

    'cli.checking-from-the-candidate' =>
        'checking {tests} from the candidate tree ...',

    'cli.one-json-action' =>
        'check action reads one JSON object describing the action: operation, target, and optionally parameters, resource, repository, recipient, context',

    'cli.name-it.name-a-few-lower' =>
        'Name {for}: a few lower-case words joined by hyphens, like owner-adjusted.',

    # Within name-it.
    'cli.name-it.the-name-is-how' =>
        'The name is how people, tests and tools refer to it, and it never changes.',

    'cli.could-be-any-of' =>
        '\'{which}\' could be any of {names}: say more of the name',

    # Why there is no driver, for each way getting one can go wrong.
    'cli.why-no-driver.could-not-be-installed' =>
        '321 could not be installed ({note})',

    # Within why-no-driver.
    'cli.why-no-driver.was-left-alone' =>
        '321 was left alone ({note})',

    # Within why-no-driver.
    'cli.why-no-driver.so-agent-enforcement-could' =>
        '{why}, so agent enforcement could not be activated.',

    # Said by lib/IZ4/CLI/Attempt.rakumod.
    'cli.what-became-of-the-iz4.no-iz-was-written' =>
        "\n" ~ 'No IZ4 was written.',

    # Said by lib/IZ4/CLI/Attempt.rakumod.
    'cli.what-became-of-the-iz4.the-iz-is-unchanged' =>
        "\n" ~ 'The IZ4 is unchanged.',

    # Said by lib/IZ4/CLI/Attempt.rakumod.
    'cli.what-became-of-the-iz4.the-iz-changed-before' =>
        "\n" ~ 'The IZ4 changed before this stopped: \'git diff IZ4\' shows how.',

    # Said by lib/IZ4/CLI/Progress.rakumod.
    'cli.retries.failed-beside-the-others' =>
        '{event} failed beside the others: running {it-or-them} alone ...',

    # Said by lib/IZ4/CLI.rakumod.
    'cli.usage-as-json.iz-agent-install-takes' =>
        'iz4 agent install takes {known}; not \'{bad}\'.',

    # How many protecting tests a run of the checks covers.
    'cli.protecting-tests' => %(
        one   => '{n} protecting test',
        other => '{n} protecting tests',
    ),

;

sub cli-in-english(--> Hash) is export { %in-english }
