# 10 — Audit Log (XgoGovAuditLog)

- **Contract:** `XgoGovAuditLog`
- **File:** `contracts/10_XgoGovAuditLog.sol` (164 lines)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made.

## Purpose in plain English

An immutable public **audit log / transparency register** for the whole suite. An auditor records **entries** — each with a category, an opaque reference id, a hash of the off-chain record, and a hash of the auditor's note. Entries are **append-only**: once recorded, an entry can never be edited or deleted. If something was recorded wrongly, the auditor records a new **correction entry that supersedes** the old one — the original stays on-chain, marked superseded, so the history is never rewritten. Anyone can check whether an entry was superseded, and verify that a stored record hash matches an expected hash.

## Key terms defined

- **Audit entry** — one log record: category, reference id, record hash, note hash, recorder, timestamp, and the id of any entry it supersedes (`0` if none).
- **Entry category** — one per contract in this suite: `General`, `Voting`, `LandRegistry`, `Benefits`, `Procurement`, `Identity`, `Treasury`, `Licences`, `Tax`, `Grants`.
- **Record hash** — the hash of the off-chain record or document being audited.
- **Note hash** — the hash of the auditor's note. The note itself is never stored on-chain.
- **Reference id** — an opaque reference to the record being audited.
- **Supersede** — to replace an entry with a correction. The old entry stays on-chain and is marked superseded; the new entry records which id it supersedes. An entry that is already superseded cannot be superseded again.
- **Verify record** — checking that the hash stored for an entry matches an expected hash (`keccak256` comparison of the two hash strings).
- **Auditor** — the address (set by the owner) that records entries and corrections.

## Key functions

| Function | What it does |
|---|---|
| `transferOwnership(newOwner)` | Owner only. Hands ownership to a new address. |
| `setAuditor(newAuditor)` | Owner only. Sets the auditor address. |
| `pause()` / `unpause()` | Auditor only. Halts / resumes new entries; reads stay open. |
| `recordEntry(category, referenceId, recordHash, noteHash)` | Auditor only, when not paused. Records an immutable entry and returns its id. Reference and record hash must be non-empty. |
| `recordCorrection(supersedesId, category, referenceId, recordHash, noteHash)` | Auditor only, when not paused. Records a new entry that supersedes an earlier one. The entry to supersede must exist and must not already be superseded. The original stays on-chain; both `EntryRecorded` and `EntrySuperseded` are emitted. |
| `verifyRecord(entryId, expectedRecordHash)` (view) | Returns true if the stored record hash matches the expected hash (compared as `keccak256` of the two strings). Reverts if the entry does not exist. |
| `getEntry(entryId)` (view) | Returns the full entry record. |
| `getEntriesByCategory(category)` (view) | Returns the list of entry ids in a category. |
| `isSuperseded(entryId)` (view) | Returns true if the entry has been superseded by a correction. |

## Key events

- `OwnershipTransferred(previousOwner, newOwner)`
- `AuditorChanged(previousAuditor, newAuditor)`
- `Paused(by)` / `Unpaused(by)`
- `EntryRecorded(entryId, category, referenceId, recorder)`
- `EntrySuperseded(entryId, supersededBy)`

## Key errors

This contract uses `require` text messages, not custom errors, e.g. `"XgoGovAuditLog: entry to supersede does not exist"`, `"XgoGovAuditLog: entry already superseded"`, `"XgoGovAuditLog: empty reference"`, `"XgoGovAuditLog: empty record hash"`, `"XgoGovAuditLog: entry does not exist"`, `"XgoGovAuditLog: caller is not auditor"`, `"XgoGovAuditLog: zero address"`.

## Inputs / outputs

- **In:** entry categories, reference ids, record hashes, note hashes, the id of an entry to supersede.
- **Out:** entry ids (starting at 1), entry records, per-category entry lists, superseded flags, hash-match results. No funds move; no personal data is stored — only hashes and opaque references.

## Links to other contracts

- **Every other contract in this suite** has a category here: `Voting` (01), `LandRegistry` (02), `Benefits` (03), `Procurement` (04), `Identity` (05), `Treasury` (06), `Licences` (07), `Tax` (08), `Grants` (09) — plus `General` for anything else. This is the suite's shared transparency register.
- **It does not call any other contract** — entries are recorded by the auditor, not automatically by the other contracts. An auditor (or an off-chain process) reads the other contracts' events and records matching entries here.
- **02 — Land Registry (`XgoGovLandRegistry`)** keeps its own permanent per-title history, which is the same append-only idea applied to one title; the audit log applies it suite-wide.
