# Copyright Nige Ltd. Author: Nigel Hamilton.
unit module IZ4::Words::EN::Register;

# What iz4 says under the key 'register.…', in English.  Each sentence is a
# template: a name in braces is a slot the code fills.  The comment above a
# sentence says the moment it is said in, for whoever rewrites or
# translates it; the code decides which sentence is said, and when.

my %in-english =

    'register.connect-to-iz4-you' =>
        'connect this IZ4 to iz4.you',

    'register.url-saved' =>
        'Register URL saved to {file}',

    'register.token-saved' =>
        'Token saved to {store} - outside the repository; do not commit it.',

    'register.save-the-url-first' =>
        'save the reports URL first: iz4 register --url=<reports URL>',

    'register.save-the-url-first-github' =>
        'save the reports URL first: iz4 register --url=<reports URL> --github',

    'register.workflow-already-set-up' =>
        '.github/workflows/iz4.yml is already set up',

    'register.workflow-written' =>
        'Wrote .github/workflows/iz4.yml: every push installs iz4 (runtime cached) and runs iz4 report',

    'register.no-token-for-github' =>
        'No reporting token yet. Mint one on the Connect CI page, then: iz4 register --token=<token> --github',

    'register.secret-stored' =>
        'Stored the token as the repository secret S2R_TOKEN (GitHub CLI).',

    'register.no-github-cli' =>
        'No GitHub CLI found. Add a repository secret named S2R_TOKEN with your token (Settings > Secrets and variables > Actions).',

    'register.secret-not-set' =>
        'the GitHub CLI could not set the secret ({why}). Sign in with: gh auth login, then run: iz4 register --github',

    'register.commit-and-push' =>
        'Next: commit and push {file} and .github/workflows/iz4.yml; every push then reports.',

    'register.reports-to' =>
        '{name} reports to {url}',

    'register.no-token-yet' =>
        'No reporting token yet. Mint one on the project\'s Connect CI page, then:' ~ "\n" ~ '  iz4 register --token=<token>',

    'register.commit-it-first' =>
        '{name} has uncommitted changes. A checkpoint records the committed declaration, so commit it first, then: iz4 register',

    'register.submitted' =>
        'submitted {report} ({name} at {rev})',

    'register.unreachable' =>
        'register unreachable: {reply}',

    'register.answered-to-the-report' =>
        'register answered {code} to the report: {reply}',

    'register.evidence-first' =>
        'No checkpoint recorded: the register needs evidence for this revision first.',

    'register.did-not-reach' =>
        'No checkpoint recorded. The report went through; run iz4 register again when the register is reachable.',

    'register.nothing-recorded' =>
        'No checkpoint recorded.',

    'register.already-registered' =>
        'Registered declaration: checkpoint {sequence} already records this declaration; nothing new to record.',

    'register.the-card' =>
        'card: {card}',

    'register.the-badge-for-your-readme' =>
        'the card link and badge for your README',

    'register.paste-into-readme' =>
        'Markdown (paste into README.md):',

    'register.no-token' =>
        'no reporting token; run \'iz4 register\' for the steps',

    'register.evidence-only' =>
        'Evidence only: digests, counts and check outcomes. The text of the IZ4 is never sent.',

    'register.sends-it' =>
        'sends it, once registered',

    'register.the-document' =>
        '  iz4 report preview --json   the document itself',

    'register.answered' =>
        'register answered {code}: {message}',

    'register.registered.registered-declaration-checkpoint-revision' =>
        'Registered declaration: checkpoint {sequence} (revision {rev}',

    # Within registered.
    'register.registered.follows-checkpoint' =>
        ', follows checkpoint {predecessor})',

    # Within registered.
    'register.registered.the-first' =>
        ', the first)',

    # What the register's refusal means, and the step that puts it right.
    'register.turned-down.no-checkpoint-recorded-publish' =>
        'No checkpoint recorded. Publish the project\'s card on iz4.you first (the IZ4 Trademark Licence is accepted there, never here), then: iz4 register',

    # Within turned-down.
    'register.turned-down.no-checkpoint-recorded-the' =>
        'No checkpoint recorded: the register holds no report for revision {rev}. Run: iz4 report, then: iz4 register',

    # Within turned-down.
    'register.turned-down.no-checkpoint-recorded-the-2' =>
        'No checkpoint recorded: the register\'s report for this revision carries no declaration digest. Make sure {name} is committed, then: iz4 report, then: iz4 register',

    # Within turned-down.
    'register.turned-down.no-checkpoint-recorded-the-3' =>
        'No checkpoint recorded: the register\'s evidence for revision {rev} carries a different digest from this file. Commit the file as it is, then: iz4 report, then: iz4 register',

    # Within turned-down.
    'register.turned-down.no-checkpoint-recorded-the-4' =>
        'No checkpoint recorded: the register rejected the token. Mint a new one on the project\'s Connect CI page, then: iz4 register --token=<token>',

    'register.the-badge-is-live.the-badge-is-served' =>
        'The badge is served live by the register and renders the card\'s',

    # Within the-badge-is-live().
    'register.the-badge-is-live.current-evidence-embedding-it' =>
        'current evidence; embedding it claims nothing the card cannot back.',

    # Said by 'iz4 register' on a project not yet connected: the steps, and what
    # a report carries.
    'register.how-to-connect' =>
        '{name} is not connected to a register yet.' ~ "\n"
        ~ '' ~ "\n"
        ~ 'To make it discoverable on the IZ4 register:' ~ "\n"
        ~ '  1. Sign up first (email passcode): {register-start}' ~ "\n"
        ~ '  2. Create a project there and mint a reporting token (shown once)' ~ "\n"
        ~ '  3. Connect this IZ4 (add --github to set up GitHub Actions too):' ~ "\n"
        ~ '       iz4 register --url=<the project\'s reports URL> --token=<the token>' ~ "\n"
        ~ '  4. Submit evidence: iz4 report' ~ "\n"
        ~ '  5. Publish the card on iz4.you, then record a checkpoint: iz4 register' ~ "\n"
        ~ '' ~ "\n"
        ~ 'A report carries presence, digest, counts and check outcomes -' ~ "\n"
        ~ 'never the text of your IZ4. Only register and report, and the' ~ "\n"
        ~ 'agent behind suggest, reach the network; every other iz4' ~ "\n"
        ~ 'command stays offline.' ~ "\n"
        ~ '',

    # Printed by every 'iz4 register': what registering includes, and where it is accepted.
    'register.trademark-licence-note' =>
        'Registering a project on iz4.you includes the IZ4 Trademark Licence' ~ "\n"
        ~ '({licence}): permission to use the IZ4 name and' ~ "\n"
        ~ 'badge while the project keeps the foundation intact.' ~ "\n"
        ~ 'You accept it on iz4.you when you publish the card, not here. Your' ~ "\n"
        ~ 'rights under the Apache License 2.0 are unchanged, and nothing in iz4' ~ "\n"
        ~ 'needs registration.' ~ "\n"
        ~ '  {url}',

    # Said by lib/IZ4/Register.rakumod.
    'register.set-github-secret.gh-secret-set-failed' =>
        'gh secret set failed',

    # Said by lib/IZ4/Register.rakumod.
    'register.submit-report.network-request-failed' =>
        'network request failed',

;

sub register-in-english(--> Hash) is export { %in-english }
