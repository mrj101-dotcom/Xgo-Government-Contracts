# 06 — Treasury (XgoGovTreasury)

- **Contract:** `XgoGovTreasury`
- **File:** `contracts/06_XgoGovTreasury.sol` (198 lines)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made.

## Purpose in plain English

A public treasury for budgeted spending with **multi-approver (multi-sig style) approvals**. Anyone can propose a spend — a purpose, a budget line (such as `"health-2026"` or `"roads-q3"`), a document hash, a recipient and an amount. A set of approvers then votes: once the number of approvals reaches the required threshold the proposal is approved, and once so many approvers have rejected it that it can no longer reach the threshold, it is rejected. Approved proposals are marked paid once the money has actually been sent off-chain. No funds are held or moved here — amounts are accounting records only.

## Key terms defined

- **Spending proposal** — a proposed payment: purpose, budget line, document hash, recipient (payee address only), amount, approval and rejection counts, status, proposer, creation time.
- **Budget line** — a label for which budget the spend comes from, e.g. `"health-2026"`, `"roads-q3"`.
- **Approver** — an address in the owner-managed approver set. Only approvers can approve or reject proposals.
- **Approvals required** — the threshold: how many distinct approver approvals a proposal needs. Set at deployment (constructor argument) and changeable by the owner, never above the approver count.
- **Proposal status** — `Pending`, `Approved`, `Rejected`, `Paid`, `Cancelled`.
- **Multi-sig style** — no single person can approve a spend alone (unless the threshold is 1); the threshold must be met by distinct approvers.

## Key functions

| Function | What it does |
|---|---|
| Constructor `_approvalsRequired` | Sets the approvals threshold (must be positive). The deployer becomes the owner and the first approver (`approverCount` starts at 1). |
| `transferOwnership(newOwner)` | Owner only. Hands ownership to a new address. |
| `pause()` / `unpause()` | Owner only. Halts / resumes new proposals and approvals; reads stay open. |
| `addApprover(approver)` | Owner only. Adds an address to the approver set. |
| `removeApprover(approver)` | Owner only. Removes an approver, but only if the approver count would stay above the approvals-required threshold. |
| `setApprovalsRequired(newRequired)` | Owner only. Changes the threshold; must be positive and no more than the approver count. |
| `createProposal(purpose, budgetLine, documentHash, recipient, amount)` | Anyone, when not paused. Creates a spending proposal and returns its id. Purpose must be non-empty, recipient non-zero, amount positive. |
| `approveProposal(proposalId)` | Approver only, when not paused. Records one approval (an approver cannot approve twice, and cannot approve after rejecting). At the threshold the proposal becomes `Approved` and `ProposalFinalised` is emitted. |
| `rejectProposal(proposalId)` | Approver only, when not paused. Records one rejection. Once rejections exceed `approverCount - approvalsRequired`, the proposal can no longer reach the threshold and becomes `Rejected`. |
| `markPaid(proposalId)` | Owner only. Records that an approved proposal has been paid off-chain. No funds move here. |
| `cancelProposal(proposalId)` | The proposer or the owner. Cancels a proposal that is still pending. |
| `getProposal(proposalId)` (view) | Returns the full spending proposal record. |

## Key events

- `OwnershipTransferred(previousOwner, newOwner)`
- `Paused(by)` / `Unpaused(by)`
- `ApproverAdded(approver)` / `ApproverRemoved(approver)`
- `ApprovalsRequiredChanged(previousRequired, newRequired)`
- `ProposalCreated(proposalId, proposer, budgetLine, amount)`
- `ProposalApproved(proposalId, approver, approvals)`
- `ProposalRejected(proposalId, rejecter, rejections)`
- `ProposalFinalised(proposalId, status)` — emitted when a proposal reaches `Approved` or `Rejected`.
- `ProposalPaid(proposalId, recipient, amount)`
- `ProposalCancelled(proposalId, canceller)`

## Key errors

This contract uses `require` text messages, not custom errors, e.g. `"XgoGovTreasury: caller is not an approver"`, `"XgoGovTreasury: already approved"`, `"XgoGovTreasury: already rejected"`, `"XgoGovTreasury: proposal not pending"`, `"XgoGovTreasury: proposal not approved"`, `"XgoGovTreasury: would drop below required approvals"`, `"XgoGovTreasury: invalid requirement"`, `"XgoGovTreasury: approvals required must be positive"`, `"XgoGovTreasury: already an approver"`, `"XgoGovTreasury: not an approver"`, `"XgoGovTreasury: not authorised"`, `"XgoGovTreasury: empty purpose"`, `"XgoGovTreasury: amount must be positive"`, `"XgoGovTreasury: zero address"`.

## Inputs / outputs

- **In:** purposes, budget lines, document hashes, recipient addresses, amounts, approver addresses, approval thresholds.
- **Out:** proposal ids (starting at 1), approval / rejection counts, final statuses. Amounts are accounting records only; payment happens off-chain. No personal data is stored.

## Links to other contracts

- **01 — Voting (`XgoGovVoting`)** is the decision side: a passed proposal can become a treasury spending proposal; voting decides, the treasury records the approved spend.
- **03 — Benefits (`XgoGovBenefits`)**, **04 — Procurement (`XgoGovProcurement`)** and **09 — Grants (`XgoGovGrants`)** are the three ways public money goes out (benefits, awarded tenders, grants); the treasury is where each of those spends is budgeted and multi-approved.
- **08 — Tax (`XgoGovTax`)** is the money coming in; the treasury is the money going out.
- **10 — Audit Log (`XgoGovAuditLog`)** has a `Treasury` entry category, so spending proposals and payments can be recorded in the public audit register.
