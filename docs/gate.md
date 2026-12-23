<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# The gate: a promise changes only by agreement

`iz4 gate` compares two states of a repository, the IZ4 and the tests that
name its promises, and says in a word what a change does to what the
software promises. Nothing in it is a judgement about the code; it is about
commitments, and whether a person has agreed to them.

| Outcome | Meaning |
|---|---|
| `pass` | no commitment or protection changed, and every check that could run passed |
| `agreement-required` | a commitment changed: a promise added, revised, withdrawn, `IS FOR` changed, or a test that protects a promise removed or rewritten; a person says yes |
| `blocked` | something no approval lifts: a failing linked test, an invalid IZ4, an altered foundation, a reused name |
| `unassessed` | a check could not run; nothing is claimed |

A protecting test that only gains checks asks nobody: every line it had is
still there, in order, and nothing added could stop it early (a skip, an
exit, a return, a new block around the old lines). Its checks run like any
other. Any other change to what it asserts is put to a person.

`iz4 init` installs it as the commit hook in a Git repository, so a commit
that changes a promise stops and asks you there and then.

As a commit hook the gate is silent unless something needs you. An ordinary
commit prints nothing. A held one says what was protected, in the promise's
own words, and the one step that puts it right:

```text
iz4 kept this commit back: the test for charged-once failed.

  ✕ charged-once  A customer is charged once for an order.
                  t/charged-once.t failed

next:  make t/charged-once.t pass
       then commit again
```

`iz4 gate --staged` shows the whole table whenever you want it.

The gate judges what is staged, since that is what a commit takes. An IZ4
or a protecting test you have edited and not staged was not judged, and the
gate says so in place of letting a pass read as "nothing changed":

```
  ? nothing judged: nothing is staged, and IZ4 has changes that are not staged

next:  git add IZ4   then iz4 gate again
```

As a commit hook it stays silent about them: committing something else is
your choice.

## Approving

```text
$ git commit -m "..."
PROMISE charged-once.orders.honeywillow.com added: A customer is charged once for an order.
  WHEN every order
  PROTECTS a customer's money
Is that right? [y yes / n no / s show the change]
```

`iz4 approve` walks each change, one at a time. `y` agrees, `n` stops, and
`s` shows the whole change as Git has it, then asks again. It finds your
key, signs the approval for that exact tree, and offers to push it. An
approval covers only what was shown: a changed file is a new proposal. It
is a person's act; an agent never supplies it.

A yes is only worth having if you saw what you agreed to. A changed test
is shown with the lines that changed in it, and a test that protects
several promises is one question, not one for each:

```text
  Protection of 3 promises: rewritten - the assertions in t/end-to-end.t changed; whether it still protects each of them is for a person to say
    authority-is-intersection.cli.example.com
    confidential-learning.cli.example.com
    work-package-immutable.cli.example.com
  What changed in t/end-to-end.t:
    - $m.layout = 'mind';
    + $m.layout = 'terrain';
Does it still protect them? [y yes / n no / s show the change]
```

Where a test says a promise no longer holds, approve asks which is right:
the software, the promise, or neither yet. Choosing the promise lets you
reword it; choosing the software keeps the promise and the commit stops.

## What each promise requires, on its card

Software does not settle all at once, and not all of it at the same
pace. Each promise says on its own card what a change to it requires and
what is checked, and the gate reads the card:

| the card says | a change to its words | a failing linked test |
|---|---|---|
| `CHANGES REQUIRE no approval; current promise still applies` | waits for nobody; the gate says one line | reported, holds nothing |
| `CHANGES REQUIRE signed human approval for the exact change` | waits for your signed yes | holds the commit |
| `CHANGES REQUIRE verified foundation release only` (the foundation) | no project approval can make it | holds the commit; the words are matched to the canonical foundation |

A new invariant is born exploring. `iz4 establish NAME` writes the second
pair on its card, so a payments project can explore everywhere while the one
promise that matters is established from its first day. `iz4 explore NAME`
writes the first pair again. Raising what an invariant requires is free.
Lowering it waits for a yes, and so does renaming, removing or replacing an
established promise, and weakening or unlinking a test that names it: what
governs a change is what the base declared, so a candidate cannot lower a
promise's requirement and use the lower one in the same step. A commit that
raises a requirement is held to what it asks: a failing test on a promise
the candidate establishes holds the commit.

A change to the file as a whole, its purpose or its people, waits for a yes
unless every invariant of the project's own is exploring. Removing the file
always waits.

Where every invariant of the project's own is exploring, the gate says what it
noticed in one line and asks for nothing. The foundation holds in every case:
a changed word in it is blocked, and no approval lifts that.

### The runner is a trust boundary

The gate runs the tests that name a promise with the runner for their
language, or the one `IZ4_CHECK_CMD` or `--check-cmd` names. That command
comes from the environment, not from the tree: a project cannot weaken it
from inside a commit, but whoever controls the environment can point it at a
runner that always succeeds. A local hook runs with the committer's
authority. Where that matters, enforce at a boundary the committer does not
control: a required CI check on the protected branch, running the same gate
with its own runner and allowed signers. A required blocking check that did
not run is `unassessed`, never a pass.

## For tools

`iz4 gate --staged --json` gives the proposal as data: `outcome`,
`changes`, `protections`, `checks`, `proposal_digest`, and `words`, the
proposal in plain language for a page to show a person. `unstaged` lists
the IZ4 and the protecting tests the working tree holds differently from
what is staged, which the gate therefore did not judge; it is empty when a
revision is compared. `--enforce` makes
the outcome the exit code (0 pass, 2 agreement required, 3 blocked, 4
unassessed, 1 error). Approvals are `refs/iz4/approvals/<tree>` in Git.

More: [iz4.you](https://iz4.you).

The gate runs the protecting tests one at a time. `iz4 status` runs eight
at once and runs any failure again alone before calling an invariant
broken: a test that fails beside the others and passes alone is reported
as exactly that. Tests that share a database or a port collide when run
together; `git config iz4.jobs 1` says so once for the repository, and
every command honours it. `IZ4_JOBS` sets the number for one run.
