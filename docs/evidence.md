<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Signed evidence about promises

iz4 can name one promise exactly, write the statement its owner would sign,
and check a pack of signed statements, all on this machine with nothing
sent anywhere. This is the local half of the IZ4 exchange contract
(Appendix A of the signed-promises brief, draft 1, 1 January 2027).

## What each command does

```sh
iz4 promise inspect charged-once --json
iz4 promise statement charged-once --revision iz4-invariant/5:… > statement.json
iz4 promise sign charged-once --revision iz4-invariant/5:… --key owner.key
iz4 evidence verify evidence --trust trust.json
iz4 promise links charged-once --pack evidence --trust trust.json
iz4 evidence preview evidence --public=claim
iz4 evidence send evidence
```

- `promise inspect` prints the PromiseRef (`iz4-promise-ref/1`).
  - `authority` is the file's namespace. iz4 cannot check who owns a
    domain, so the document says `authority_checked: false`.
  - `invariant_id` is the promise's full name.
  - `revision` is `iz4-invariant/5:` and the digest of its exact words.
  - `document_sha256` is the file's exact bytes.
  - `foundation` is `iz4.you/foundation sha256:` and the digest of the
    foundation's canonical cards.
  - `profile` is `iz4-card/1`: the nearest IZ4 file, in cards, standing
    alone (an IZ4 inherits nothing from another file), its wording
    digested by iz4-invariant/5.
- `promise statement` writes the exact bytes of an in-toto Statement v1
  with a `promise/v1` predicate, unsigned. The revision you reviewed is
  given back and checked again. If the words changed since, or the file
  has changes no commit holds, nothing is written.
- `promise sign` shows what it is about to declare, asks for your yes
  (or takes `--yes`), and signs the same statement with your Cosign key
  into a local pack (`evidence/` unless `--out` says otherwise). The
  pack holds the bundle, and the file's bytes it is about. Cosign is
  told of no service, and runs with the network shut away where `bwrap`
  is on the machine: nothing leaves, and no public record is made.
- `evidence verify` reads an `iz4-exchange/1` folder as untrusted. It
  checks the layout, the sizes, every digest from the bytes, the DSSE
  envelope and each statement against its schema. It exits 0 when every
  signature checked, 4 when not every one could be, and 3 when anything
  is refused. With `--trust`, each signature is checked by Cosign
  against the keys you trust for that kind of statement.

- `evidence preview` says what sending the pack to iz4.you would send,
  before anything is sent: each statement the register would receive,
  what it speaks for, and which of its parts (the promise, the claim,
  the evidence, the implementation's identity) would show to anyone and
  which only to your workspace. Everything is private unless `--public`
  names it. The register holds a statement whole either way; what stays
  here is what the register does not take: statements of a kind it does
  not hold, and the files the statements are about. It sends nothing.

- `evidence send` is the one step that sends. It shows what the preview
  shows, asks for a yes (or takes `--yes`), then sends each statement, as
  its exact bundle, to the register this project reports to, with the
  project's reporting token. There every statement is private to your
  workspace; which parts anyone may see is decided on the register, by a
  person there, never by this command. The register takes statements
  only from a token a person in the workspace has let send them, and
  says "received", never "accepted". Exit 0 all received, 1 one or more
  not taken, 2 you said no.

- `promise links` says what implements a promise and who relies on it,
  as a pack shows. Only claims about the promise's whole PromiseRef
  count; claims about another wording of it are counted and kept apart.
  Each link has a standing:
  - `evidenced`: the newest report passed, and every signature behind it
    checked against a trusted key;
  - `unchecked`: the newest report passed, and not every signature was
    checked;
  - `failed`: a check failed or erred, or a build bound something other
    than it claimed (a failure is shown whoever signed it);
  - `declared`: no report;
  - `incomplete`: a check was skipped, or none was reported;
  - `needs-review`: a reliance whose mapping is not `exact` or
    `local_subset` passes only once a person has judged it;
  - `broken`: a reliance on an implementation the pack does not hold;
  - `withdrawn`: its maker took it back. It stays listed.

## The trust file

The keys you trust, and for what. It is yours: nothing in a pack adds to
it.

```json
{
  "schema": "iz4-trust/1",
  "keys": [
    { "name": "owner",    "key": "owner.pub",    "may": { "declare": ["shop.example.com"] } },
    { "name": "dispatch", "key": "dispatch.pub", "may": { "implement": ["dispatch.example"], "verify": ["dispatch.example"] },
      "until": "2027-06-30T00:00:00Z" }
  ]
}
```

- `key` is a Cosign public key, beside the trust file.
- `may` gives the key roles, each with the names it covers:

  | Role | Signs | Covers the name in |
  |---|---|---|
  | `declare` | promise/v1 | the promise's authority |
  | `implement` | implementation/v1 | `software` |
  | `rely` | reliance/v1 | `consumer` |
  | `verify` | verification/v1 | the software or consumer of the claim it reports on |
  | `release` | srcpans recipe-release/v1 | `recipe` |

  A withdrawal needs the role and scope of the statement it withdraws.
- A scope covers a name equal to it, or one that starts with it and a
  `/`: `dispatch.example` covers `dispatch.example/batch-orders-python`,
  never `dispatch.example.org`. No wildcards; an absent role gives nothing.
- `until`, when given, is when the key stops counting; `"revoked": true`
  stops it now.

Who signed is Cosign's answer; whether that key may say it is the trust
file's. A good signature from a key that may not is left unavailable,
never counted, with the reason: `ROLE_NOT_GIVEN`, `SCOPE_NOT_GIVEN`,
`KEY_REVOKED`, `KEY_EXPIRED`, or `CLAIM_NOT_HERE` for a verification
or withdrawal whose statement is not there to judge it by. These are the
roles, rule and reasons srcpans.trust/1 uses; srcpans calls the same
state `valid_untrusted`. Only Cosign v3.1.7, the version the tests have
seen, is used.

## What a signature does not say

A signed `promise/v1` says who declared a promise in a file. It does not
approve a change, replace the signed human approval `iz4 approve` asks
for, grant trademark rights, move a promise from exploring to
established, or say that code passed a check. Only a `verification/v1`
from a runner reports checks, and only for the exact subject it names.

A signature iz4 could not check against a key the person trusts is
`unavailable`, never valid.

## Ownership and compatibility

| Brief | In iz4 today | Decision |
|---|---|---|
| PromiseRef `revision` | the card digest, iz4-invariant/5 | used, prefixed with its rule name |
| PromiseRef `foundation` | `FOUNDATION-CARD-DIGEST`, pinned by `t/05` | used as it is |
| "nearest-file resolution, inherited protections" | nearest file; an IZ4 stands alone, with no inheritance (owner ruling, 2026-12-08) | the profile says so; nothing is inherited |
| owner approval | `iz4 approve`, signed with the owner's SSH key, kept under `refs/iz4/approvals` | unchanged; a Sigstore signature never stands in for it |
| report to the register | `iz4-report/2`: counts, digests and outcomes only | unchanged; packs are local files |
| the proposed commands | `iz4 promise inspect`, `iz4 promise statement`, `iz4 evidence verify` | in, with `promise sign` and `promise links`; `evidence import` and `promise impact` are not yet |

## What is not done yet

- Which checks a project requires. Today a link passes when every check
  its newest report names passed; a project policy naming the checks it
  requires is next.
- The impact of a new revision, and a local index across packs.
- Deciding on the register which parts of a statement are public: the
  register holds that rule (register.iz4.you `docs/signed-evidence.md`),
  and its page for it comes next.
