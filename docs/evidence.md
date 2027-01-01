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
iz4 evidence verify evidence --json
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
- `evidence verify` reads an `iz4-exchange/1` folder as untrusted. It
  checks the layout, the sizes, every digest from the bytes, the DSSE
  envelope and each statement against its schema. It exits 0 when every
  signature checked, 4 when not every one could be, and 3 when anything
  is refused.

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
| the proposed commands | `iz4 promise inspect`, `iz4 promise statement`, `iz4 evidence verify` | in; `promise sign`, `evidence import`, `promise links`, `promise impact` and `evidence preview` are not yet |

## What is not done yet

- Signing and checking signatures. The brief asks for a pinned Cosign
  adapter. No Cosign or Sigstore client is installed on the machine that
  built this. Until one is, `evidence verify` reports every signature as
  unavailable.
- Links between promises (implementation and reliance), the impact of a
  new revision, a local index, and previews of what would leave the
  machine.
- Everything on the register's side.
