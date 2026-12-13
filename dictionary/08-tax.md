# 08 — Tax (XgoGovTax)

- **Contract:** `XgoGovTax`
- **File:** `contracts/08_XgoGovTax.sol` (214 lines)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made.

## Purpose in plain English

Simple tax / levy collection and remittance records. A tax authority issues an **assessment** — a bill for a taxpayer, for a tax type (such as `"land-levy"`, `"business-levy"` or `"service-fee"`), a period (such as `"2026-Q3"`), an amount due and a due date. Payments made off-chain are recorded as **remittances** against the assessment, each with a receipt hash; the contract blocks overpayment, and an assessment becomes `Paid` once the amount paid equals the amount due. Assessments can be marked overdue, waived, disputed by the taxpayer, and the dispute resolved. No funds are collected or moved here — amounts are accounting records only.

## Key terms defined

- **Assessment** — a tax bill: taxpayer, taxpayer reference, tax type, period, amount due, amount paid, due date, status, issue time.
- **Taxpayer reference** — an opaque reference for the taxpayer. No personal data, income details or ID numbers on-chain.
- **Tax type** — a plain label such as `"land-levy"`, `"business-levy"` or `"service-fee"`.
- **Period** — the period the assessment covers, e.g. `"2026-Q3"`.
- **Assessment status** — `Issued`, `Paid`, `Overdue`, `Waived`, `Disputed`.
- **Remittance** — a recorded payment against an assessment: assessment id, payer, amount, receipt hash, payment time.
- **Receipt hash** — the hash of the off-chain payment receipt.
- **Outstanding** — amount due minus amount paid.
- **Dispute** — the taxpayer's formal objection to an assessment. If the dispute is upheld the assessment returns to `Issued`; if not, it is `Waived`.
- **Tax authority** — the address (set by the owner) that issues, waives and resolves assessments.

## Key functions

| Function | What it does |
|---|---|
| `transferOwnership(newOwner)` | Owner only. Hands ownership to a new address. |
| `setAuthority(newAuthority)` | Owner only. Sets the tax authority. |
| `pause()` / `unpause()` | Authority only. Halts / resumes new assessments and remittances; reads stay open. |
| `issueAssessment(taxpayer, taxpayerRef, taxType, period, amountDue, dueDate)` | Authority only, when not paused. Issues an assessment and returns its id. Amount must be positive and the due date must be in the future. |
| `recordRemittance(assessmentId, amount, receiptHash)` | Anyone, when not paused. Records an off-chain payment against an issued or overdue assessment and returns the remittance id. Blocks overpayment (paid + amount must not exceed due). If the assessment is now fully paid, its status becomes `Paid` and `AssessmentPaidInFull` is emitted. |
| `markOverdue(assessmentId)` | Authority only, after the due date. Marks an issued assessment as overdue. |
| `waiveAssessment(assessmentId)` | Authority only. Waives an issued or overdue assessment. |
| `disputeAssessment(assessmentId)` | The taxpayer only. Disputes an issued or overdue assessment. |
| `resolveDispute(assessmentId, upheld)` | Authority only. Resolves a disputed assessment: if upheld it returns to `Issued`; if not upheld it becomes `Waived`. |
| `outstanding(assessmentId)` (view) | Returns amount due minus amount paid. |
| `getAssessment(assessmentId)` (view) | Returns the full assessment record. |
| `getTaxpayerAssessments(taxpayer)` (view) | Returns the list of assessment ids for a taxpayer. |
| `getAssessmentRemittances(assessmentId)` (view) | Returns the list of remittance ids for an assessment. |

## Key events

- `OwnershipTransferred(previousOwner, newOwner)`
- `AuthorityChanged(previousAuthority, newAuthority)`
- `Paused(by)` / `Unpaused(by)`
- `AssessmentIssued(assessmentId, taxpayer, taxType, period, amountDue, dueDate)`
- `RemittanceRecorded(remittanceId, assessmentId, payer, amount)`
- `AssessmentPaidInFull(assessmentId)`
- `AssessmentMarkedOverdue(assessmentId)`
- `AssessmentWaived(assessmentId, waivedBy)`
- `AssessmentDisputed(assessmentId, disputant)`
- `DisputeResolved(assessmentId, status)`

## Key errors

This contract uses `require` text messages, not custom errors, e.g. `"XgoGovTax: overpayment"`, `"XgoGovTax: assessment not payable"`, `"XgoGovTax: assessment does not exist"`, `"XgoGovTax: assessment not issued"`, `"XgoGovTax: assessment not disputed"`, `"XgoGovTax: assessment cannot be waived"`, `"XgoGovTax: assessment cannot be disputed"`, `"XgoGovTax: only taxpayer can dispute"`, `"XgoGovTax: not yet due"`, `"XgoGovTax: amount must be positive"`, `"XgoGovTax: due date must be in future"`, `"XgoGovTax: caller is not authority"`, `"XgoGovTax: zero address"`.

## Inputs / outputs

- **In:** taxpayer addresses and references, tax types, periods, amounts due, due dates, remittance amounts and receipt hashes.
- **Out:** assessment and remittance ids (starting at 1), assessment records, outstanding balances, per-taxpayer assessment lists. Amounts are accounting records only; payment happens off-chain. No personal data is stored.

## Links to other contracts

- **06 — Treasury (`XgoGovTreasury`)** is the money going out; this contract is the money coming in — remittances recorded here fund the spends approved there.
- **02 — Land Registry (`XgoGovLandRegistry`)** — its `"land-levy"` tax type is levied against land titles; a title's owner address is the taxpayer address used here.
- **10 — Audit Log (`XgoGovAuditLog`)** has a `Tax` entry category, so assessments and remittances can be recorded in the public audit register.
