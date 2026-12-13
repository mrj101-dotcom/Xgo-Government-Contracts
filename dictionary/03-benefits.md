# 03 — Benefits (XgoGovBenefits)

- **Contract:** `XgoGovBenefits`
- **File:** `contracts/03_XgoGovBenefits.sol` (211 lines)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made.

## Purpose in plain English

Benefits / welfare distribution with eligibility checks. An admin creates a **benefit program** (a named payment with a fixed amount and an optional cap on how many claims it accepts) and allowlists eligible recipients. An eligible recipient submits **one claim per program**, identified by an opaque case id. The admin approves or rejects the claim; an approved claim is then marked paid once the money has actually been sent off-chain. No funds move in this contract — amounts are accounting records only, in the smallest currency unit.

## Key terms defined

- **Benefit program** — a named scheme with an eligibility-criteria hash, a fixed benefit amount, a maximum number of claims (`maxClaims`, where `0` means no cap), a count of claims made, and an active flag.
- **Eligibility hash** — the hash of the off-chain document setting out who qualifies for a program.
- **Eligible recipient** — an address on the admin's allowlist. Only eligible recipients can submit claims.
- **Claim** — one recipient's request for payment under one program: program id, claimant, case id, amount (copied from the program), status, and submission / decision times.
- **Case id** — an opaque case reference attached to a claim. No personal data.
- **Claim status** — `Submitted`, `Approved`, `Paid`, `Rejected`, `Cancelled`.
- **Benefits admin** — the address (set by the owner) that manages recipients, programs and claim decisions. Note the state variable is called `benefitsAdmin`.

## Key functions

| Function | What it does |
|---|---|
| `transferOwnership(newOwner)` | Owner only. Hands ownership to a new address. |
| `setAdmin(newAdmin)` | Owner only. Sets the benefits admin. |
| `pause()` / `unpause()` | Admin only. Halts / resumes new claims; reads stay open. |
| `setRecipientEligibility(recipient, eligible)` | Admin only. Adds or removes a recipient from the eligibility allowlist. |
| `createProgram(name, eligibilityHash, benefitAmount, maxClaims)` | Admin only, when not paused. Creates a program and returns its id. Name must be non-empty and the amount positive. |
| `deactivateProgram(programId)` | Admin only. Switches a program off; no new claims can be made against it. |
| `submitClaim(programId, caseId)` | Any eligible recipient, when not paused. Submits one claim per program (a second claim by the same recipient for the same program is rejected); fails if the program is inactive or its claim cap is reached. Returns the claim id. |
| `approveClaim(claimId)` | Admin only. Approves a submitted claim. |
| `rejectClaim(claimId, reasonHash)` | Admin only. Rejects a submitted claim, recording a hash of the reason. |
| `markClaimPaid(claimId)` | Admin only. Records that an approved claim has been paid off-chain. No funds move here. |
| `cancelClaim(claimId)` | The claimant, the admin, or the owner. Cancels a claim that is still submitted. |
| `getClaim(claimId)` (view) | Returns the full claim record. |
| `getProgram(programId)` (view) | Returns the full program record. |

## Key events

- `OwnershipTransferred(previousOwner, newOwner)`
- `AdminChanged(previousAdmin, newAdmin)`
- `Paused(by)` / `Unpaused(by)`
- `RecipientEligibilityChanged(recipient, eligible)`
- `ProgramCreated(programId, name, benefitAmount)`
- `ProgramDeactivated(programId)`
- `ClaimSubmitted(claimId, programId, claimant, caseId)`
- `ClaimApproved(claimId, approver)`
- `ClaimPaid(claimId, amount)`
- `ClaimRejected(claimId, rejecter, reasonHash)`
- `ClaimCancelled(claimId, canceller)`

## Key errors

This contract uses `require` text messages, not custom errors, e.g. `"XgoGovBenefits: recipient not eligible"`, `"XgoGovBenefits: already claimed"`, `"XgoGovBenefits: program inactive"`, `"XgoGovBenefits: program claim cap reached"`, `"XgoGovBenefits: claim not submitted"`, `"XgoGovBenefits: claim not approved"`, `"XgoGovBenefits: claim not cancellable"`, `"XgoGovBenefits: program does not exist"`, `"XgoGovBenefits: already inactive"`, `"XgoGovBenefits: amount must be positive"`, `"XgoGovBenefits: not authorised"`, `"XgoGovBenefits: zero address"`.

## Inputs / outputs

- **In:** program names and eligibility hashes, benefit amounts, claim caps, recipient addresses, case ids.
- **Out:** program and claim ids (starting at 1), claim records and statuses. Amounts are accounting records only; payouts are settled off-chain. No personal data is stored.

## Links to other contracts

- **06 — Treasury (`XgoGovTreasury`)** is where the money for benefit programs is budgeted and approved for release; this contract records who is owed what, the treasury records the spend.
- **05 — Identity (`XgoGovIdentity`)** is a possible source of recipient eligibility in a real system, but this contract manages its own allowlist and does not call it.
- **10 — Audit Log (`XgoGovAuditLog`)** has a `Benefits` entry category, so program and claim activity can be recorded in the public audit register.
