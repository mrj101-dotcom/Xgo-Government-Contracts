# 09 — Grants (XgoGovGrants)

- **Contract:** `XgoGovGrants`
- **File:** `contracts/09_XgoGovGrants.sol` (250 lines)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made.

## Purpose in plain English

Grants funding with **milestones** and staged release of funds. An officer creates a **grant** for a grantee with a total amount, then adds **milestones** — chunks of work, each with its own amount — whose amounts must sum to no more than the grant total. The grantee submits evidence (a hash of the off-chain evidence) for a milestone; the officer verifies it or rejects it with a reason hash. Once verified, the officer releases that milestone's funds — recorded on-chain, paid off-chain. When every milestone is released and the released amount equals the grant total, the grant completes. Grants can also be suspended, reinstated, or cancelled.

## Key terms defined

- **Grant** — a funding award: title, reference id, grantee, total amount, amount released so far, status, creation time.
- **Milestone** — one stage of a grant: a description, an evidence hash, an amount, a status, and submission / verification times.
- **Milestone status** — `Pending`, `Submitted`, `Verified`, `Released`, `Rejected`.
- **Grant status** — `Active`, `Completed`, `Suspended`, `Cancelled`.
- **Evidence hash** — the hash of the off-chain evidence that a milestone was completed.
- **Reference id** — an opaque official reference for the grant. Each reference id can be used only once.
- **Released amount** — how much of the grant total has been released so far.
- **Grants officer** — the address (set by the owner) that creates grants, adds and verifies milestones, releases funds, and suspends / reinstates / cancels grants.

## Key functions

| Function | What it does |
|---|---|
| `transferOwnership(newOwner)` | Owner only. Hands ownership to a new address. |
| `setOfficer(newOfficer)` | Owner only. Sets the grants officer. |
| `pause()` / `unpause()` | Officer only. Halts / resumes new grant activity; reads stay open. |
| `createGrant(title, referenceId, grantee, totalAmount)` | Officer only, when not paused. Creates a grant and returns its id. The reference id must not have been used before and the total must be positive. |
| `addMilestone(grantId, description, amount)` | Officer only, when not paused. Adds a milestone to an active grant. The milestone amounts must sum to no more than the grant total. |
| `submitMilestone(grantId, milestoneIndex, evidenceHash)` | The grantee only, when not paused. Submits evidence for a pending milestone — or resubmits a rejected one. |
| `verifyMilestone(grantId, milestoneIndex)` | Officer only. Verifies a submitted milestone. |
| `rejectMilestone(grantId, milestoneIndex, reasonHash)` | Officer only. Rejects a submitted milestone, recording a hash of the reason. A rejected milestone can be resubmitted. |
| `releaseMilestoneFunds(grantId, milestoneIndex)` | Officer only. Records release of funds for a verified milestone (payment itself is off-chain). If every milestone is now released and the released amount equals the grant total, the grant becomes `Completed` and `GrantCompleted` is emitted. |
| `suspendGrant(grantId)` | Officer only. Suspends an active grant. |
| `reinstateGrant(grantId)` | Officer only. Reinstates a suspended grant to active. |
| `cancelGrant(grantId)` | Officer only. Cancels an active or suspended grant. |
| `getGrant(grantId)` (view) | Returns the full grant record. |
| `getMilestones(grantId)` (view) | Returns the full list of milestones for a grant. |
| `milestoneCount(grantId)` (view) | Returns how many milestones a grant has. |

## Key events

- `OwnershipTransferred(previousOwner, newOwner)`
- `OfficerChanged(previousOfficer, newOfficer)`
- `Paused(by)` / `Unpaused(by)`
- `GrantCreated(grantId, title, referenceId, grantee, totalAmount)`
- `MilestoneAdded(grantId, milestoneIndex, amount)`
- `MilestoneSubmitted(grantId, milestoneIndex, evidenceHash)`
- `MilestoneVerified(grantId, milestoneIndex, verifier)`
- `MilestoneRejected(grantId, milestoneIndex, reasonHash)`
- `FundsReleased(grantId, milestoneIndex, grantee, amount)`
- `GrantCompleted(grantId)`
- `GrantSuspended(grantId, suspender)` / `GrantReinstated(grantId, reinstater)` / `GrantCancelled(grantId, canceller)`

## Key errors

This contract uses `require` text messages, not custom errors, e.g. `"XgoGovGrants: milestones exceed grant total"`, `"XgoGovGrants: grant does not exist"`, `"XgoGovGrants: grant not active"`, `"XgoGovGrants: grant not suspended"`, `"XgoGovGrants: grant cannot be cancelled"`, `"XgoGovGrants: only grantee can submit"`, `"XgoGovGrants: milestone not submittable"`, `"XgoGovGrants: milestone not submitted"`, `"XgoGovGrants: milestone not verified"`, `"XgoGovGrants: reference already used"`, `"XgoGovGrants: empty title"`, `"XgoGovGrants: empty reference"`, `"XgoGovGrants: amount must be positive"`, `"XgoGovGrants: caller is not officer"`, `"XgoGovGrants: zero address"`.

## Inputs / outputs

- **In:** grant titles and reference ids, grantee addresses, total amounts, milestone descriptions and amounts, evidence hashes.
- **Out:** grant ids (starting at 1), milestone lists and statuses, released amounts, completion status. Amounts are accounting records only; payment happens off-chain. No personal data is stored.

## Links to other contracts

- **06 — Treasury (`XgoGovTreasury`)** is where the grant money is budgeted and multi-approved; this contract manages the grant itself and releases funds milestone by milestone.
- **04 — Procurement (`XgoGovProcurement`)** is the other way public money goes out — procurement awards by competitive sealed bids, while grants are awarded by an officer without bidding.
- **03 — Benefits (`XgoGovBenefits`)** also pays out to individuals, but as fixed-amount claims under a program; grants pay in stages against verified milestones.
- **10 — Audit Log (`XgoGovAuditLog`)** has a `Grants` entry category, so grant creation, milestone verification and fund releases can be recorded in the public audit register.
