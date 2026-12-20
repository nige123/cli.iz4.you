# What 'iz4 register', 'iz4 report' and 'iz4 badge' say, in their own words.
# The sentences live here, apart from the logic that chooses them:
# lib/IZ4/Command/Register.rakumod reaches the register and decides which
# one is said.  What the register sends back is put into words as it came,
# so these take any value.  A sentence with something in it is a sub named
# for the moment it is said; a sentence that never changes is a constant.
unit module IZ4::Command::Register::Words;

use IZ4::Register;     # the register's address and the licence it offers

# ------------------------------------------------------------ connecting

constant CONNECT-TO-IZ4-YOU is export = 'connect this IZ4 to iz4.you';

sub url-saved($file --> Str)    is export { "Register URL saved to $file" }
sub token-saved($store --> Str) is export { "Token saved to $store - outside the repository; do not commit it." }

constant SAVE-THE-URL-FIRST        is export = 'save the reports URL first: iz4 register --url=<reports URL>';
constant SAVE-THE-URL-FIRST-GITHUB is export = 'save the reports URL first: iz4 register --url=<reports URL> --github';

constant WORKFLOW-ALREADY-SET-UP is export = '.github/workflows/iz4.yml is already set up';
constant WORKFLOW-WRITTEN        is export = 'Wrote .github/workflows/iz4.yml: every push installs iz4 (runtime cached) and runs iz4 report';
constant NO-TOKEN-FOR-GITHUB     is export = 'No reporting token yet. Mint one on the Connect CI page, then: iz4 register --token=<token> --github';
constant SECRET-STORED           is export = 'Stored the token as the repository secret S2R_TOKEN (GitHub CLI).';
constant NO-GITHUB-CLI           is export =
    'No GitHub CLI found. Add a repository secret named S2R_TOKEN with your token (Settings > Secrets and variables > Actions).';

sub secret-not-set($why --> Str) is export {
    "the GitHub CLI could not set the secret ($why). Sign in with: gh auth login, then run: iz4 register --github";
}

sub commit-and-push($file --> Str) is export {
    "Next: commit and push $file and .github/workflows/iz4.yml; every push then reports.";
}

sub reports-to($name, $url --> Str) is export { "$name reports to $url" }

constant NO-TOKEN-YET is export = "No reporting token yet. Mint one on the project's Connect CI page, then:\n  iz4 register --token=<token>";

sub how-to-connect($name --> Str) is export {
    qq:to/END/;
    $name is not connected to a register yet.

    To make it discoverable on the IZ4 register:
      1. Sign up first (email passcode): {REGISTER-START}
      2. Create a project there and mint a reporting token (shown once)
      3. Connect this IZ4 (add --github to set up GitHub Actions too):
           iz4 register --url=<the project's reports URL> --token=<the token>
      4. Submit evidence: iz4 report
      5. Publish the card on iz4.you, then record a checkpoint: iz4 register

    A report carries presence, digest, counts and check outcomes -
    never the text of your IZ4. Only register and report, and the
    agent behind suggest, reach the network; every other iz4
    command stays offline.
    END
}

#| Printed by every 'iz4 register': what registering includes, and that the
#| acceptance happens on the site.  Nothing here is a prompt, and no
#| command is gated on it.
sub trademark-licence-note(--> Str) is export {
    qq:to/END/.chomp;
    Registering a project on iz4.you includes the IZ4 Trademark Licence
    ({TRADEMARK-LICENCE}): permission to use the IZ4 name and
    badge while the project keeps the foundation intact.
    You accept it on iz4.you when you publish the card, not here. Your
    rights under the Apache License 2.0 are unchanged, and nothing in iz4
    needs registration.
      {TRADEMARK-LICENCE-URL}
    END
}

# ------------------------------------------------------------ a checkpoint

sub commit-it-first($name --> Str) is export {
    "$name has uncommitted changes. A checkpoint records the committed declaration, so commit it first, then: iz4 register";
}

sub submitted($report, $name, $rev --> Str)       is export { "submitted $report ($name at $rev)" }
sub unreachable($reply --> Str)                   is export { "register unreachable: $reply" }
sub answered-to-the-report($code, $reply --> Str) is export { "register answered $code to the report: $reply" }
sub answered($code, $message --> Str)             is export { "register answered $code: $message" }

constant EVIDENCE-FIRST   is export = 'No checkpoint recorded: the register needs evidence for this revision first.';
constant DID-NOT-REACH    is export = 'No checkpoint recorded. The report went through; run iz4 register again when the register is reachable.';
constant NOTHING-RECORDED is export = 'No checkpoint recorded.';

sub registered($sequence, $rev, $predecessor --> Str) is export {
    "Registered declaration: checkpoint $sequence (revision $rev"
        ~ ($predecessor.defined ?? ", follows checkpoint $predecessor)" !! ", the first)");
}

sub already-registered($sequence --> Str) is export {
    "Registered declaration: checkpoint $sequence already records this declaration; nothing new to record.";
}

sub the-card($card --> Str) is export { "card: $card" }

#| What the register's refusal means, and the step that puts it right.
sub turned-down($error, :$name!, :$rev! --> Str) is export {
    given $error {
        when 'not_registered'  { "No checkpoint recorded. Publish the project's card on iz4.you first (the IZ4 Trademark Licence is accepted there, never here), then: iz4 register" }
        when 'no_evidence'     { "No checkpoint recorded: the register holds no report for revision $rev. Run: iz4 report, then: iz4 register" }
        when 'no_declaration'  { "No checkpoint recorded: the register's report for this revision carries no declaration digest. Make sure $name is committed, then: iz4 report, then: iz4 register" }
        when 'digest_mismatch' { "No checkpoint recorded: the register's evidence for revision $rev carries a different digest from this file. Commit the file as it is, then: iz4 report, then: iz4 register" }
        when 'unauthorized'    { "No checkpoint recorded: the register rejected the token. Mint a new one on the project's Connect CI page, then: iz4 register --token=<token>" }
        default                { NOTHING-RECORDED }
    }
}

# ------------------------------------------------------------ the badge

constant THE-BADGE-FOR-YOUR-README is export = 'the card link and badge for your README';
constant PASTE-INTO-README         is export = 'Markdown (paste into README.md):';
constant THE-BADGE-IS-LIVE         is export = (
    'The badge is served live by the register and renders the card\'s',
    'current evidence; embedding it claims nothing the card cannot back.',
);

# ------------------------------------------------------------ a report

constant NOT-CONNECTED is export = "not connected to a register; run 'iz4 register' for the steps";
constant NO-TOKEN      is export = "no reporting token; run 'iz4 register' for the steps";
constant EVIDENCE-ONLY is export = 'Evidence only: digests, counts and check outcomes. The text of the IZ4 is never sent.';
constant SENDS-IT      is export = 'sends it, once registered';
constant THE-DOCUMENT  is export = '  iz4 report preview --json   the document itself';
