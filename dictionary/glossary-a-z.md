# Government Contracts Glossary A–Z

Plain-English definitions for beginners. Every term here is used in the Xgo government contracts (see the per-contract files in this folder). All contracts are original Xgo code, **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No real funds move in any contract; amounts are accounting records only, and no personal data is stored on-chain — only hashes, opaque references and addresses.

## A

- **Abstain** — a vote that counts toward quorum but neither for nor against (01 — Voting). Choice `2`.
- **Accounting amount** — a number recorded on-chain in the smallest currency unit that stands for money to be paid off-chain. Nothing in these contracts holds or moves real funds (03 — Benefits, 04 — Procurement, 06 — Treasury, 08 — Tax, 09 — Grants).
- **Active** — currently in force. A proposal (01), a title (02), a program (03), a licence (07) or a grant (09) can be active; inactive ones stay readable but cannot be used.
- **Admin** — the address, set by the owner, that runs day-to-day operations in 01 — Voting and 03 — Benefits (called `benefitsAdmin` in 03).
- **Allowlist** — a list of addresses permitted to do something: eligible voters (01) and eligible recipients (03) are allowlisted by the admin; trusted issuers (05) are allowlisted by the owner.
- **Approvals required** — the threshold of distinct approver approvals a treasury proposal needs before it is approved (06 — Treasury). Set at deployment and changeable by the owner, never above the approver count.
- **Approver** — an address in the treasury's approver set. Only approvers can approve or reject spending proposals (06 — Treasury).
- **Assessment** — a tax bill: taxpayer, tax type, period, amount due, amount paid, due date and status (08 — Tax).
- **Audit entry** — one record in the audit log: category, reference id, record hash, note hash, recorder, timestamp, and the id of any entry it supersedes (10 — Audit Log).
- **Audit log** — the immutable public transparency register (10 — Audit Log). Entries are append-only; corrections supersede, never delete.
- **Auditor** — the address, set by the owner, that records entries and corrections in the audit log (10 — Audit Log).
- **Authority** — the role holder that runs a contract day to day: the registrar (02), the licensing authority (07) and the tax authority (08). The procurement officer (04) and grants officer (09) play the same role under a different name.
- **Award** — giving a tender to the lowest revealed bid at or under budget (04 — Procurement).

## B

- **Benefit amount** — the fixed payment recorded for a benefit program, paid to each approved claimant off-chain (03 — Benefits).
- **Benefit program** — a named welfare scheme with an eligibility-criteria hash, a fixed benefit amount, an optional claim cap and an active flag (03 — Benefits).
- **Bid** — a supplier's price offer on a tender, first submitted sealed (a hash commitment) and later revealed (04 — Procurement).
- **Bid deadline** — the end of the bidding window; after it, no new bids can be submitted, only reveals (04 — Procurement).
- **Budget** — the maximum amount a tender can be awarded for (04 — Procurement), or the budget line a treasury spend comes from (06 — Treasury).
- **Budget line** — a label for which budget a treasury spend comes from, e.g. `"health-2026"`, `"roads-q3"` (06 — Treasury).

## C

- **Cancel / cancelled** — stopping something that is still in progress: a proposal (01, 06), a title (02), a claim (03), a tender (04) or a grant (09). Cancelled items stay on-chain as a record.
- **Case id** — an opaque case reference attached to a benefit claim. No personal data (03 — Benefits).
- **Claim** — one recipient's request for a benefit payment under one program (03 — Benefits). One claim per recipient per program.
- **Claim cap** — the maximum number of claims a benefit program accepts (`maxClaims`); `0` means no cap (03 — Benefits).
- **Commitment** — `keccak256(abi.encodePacked(amount, secret))`, the sealed hash a bidder submits so their price stays hidden until reveal (04 — Procurement).
- **Credential** — the on-chain record for one off-chain identity credential: its hash, holder, issuer, type, issue and expiry times, and status (05 — Identity).
- **Credential hash** — the `keccak256` hash of an off-chain credential. The credential itself never goes on-chain (05 — Identity).
- **Credential type** — a plain label for a credential, e.g. `"proof-of-age"`, `"residency"`, `"licence-check"` (05 — Identity).

## D

- **Deadline** — the time by which something must happen: the end of voting on a proposal (01), the end of bidding (04) or the end of the reveal window (04).
- **Deactivate** — switching a benefit program off so no new claims can be made against it (03 — Benefits).
- **Description hash** — a hash of off-chain proposal text, stored instead of the text itself (01 — Voting).
- **Dispute** — a taxpayer's formal objection to a tax assessment (08 — Tax). If upheld, the assessment returns to `Issued`; if not, it is `Waived`.
- **Document hash** — a hash of an off-chain document (a title deed, tender specification, licence document or treasury supporting papers). The document stays off-chain; the hash proves what was recorded (02, 04, 06, 07).

## E

- **Eligible recipient** — an address on the benefits admin's allowlist, permitted to submit claims (03 — Benefits).
- **Eligible voter** — an address on the voting admin's allowlist, permitted to vote (01 — Voting).
- **Eligibility hash** — a hash of the off-chain document setting out who qualifies for a benefit program (03 — Benefits).
- **Encumber / encumbrance** — noting a restriction or claim against a land title. An encumbered title cannot be transferred until the encumbrance is cleared (02 — Land Registry).
- **Entry category** — the audit log's classification of an entry, one per contract in the suite: `General`, `Voting`, `LandRegistry`, `Benefits`, `Procurement`, `Identity`, `Treasury`, `Licences`, `Tax`, `Grants` (10 — Audit Log).
- **Event** — a log a contract emits when something happens (e.g. `ProposalCreated`, `TitleTransferred`, `ClaimPaid`). Events are how front-ends and auditors find out what happened. Every state change in this suite emits an event.
- **Evidence hash** — the hash of off-chain evidence that a grant milestone was completed (09 — Grants).
- **Executed** — a passed voting proposal marked as carried out. Execution itself happens off-chain and is only recorded here (01 — Voting).
- **Expiry / expires at** — the time after which a credential (05) or a licence (07) is no longer valid. `0` means no expiry for a credential.

## F

- **Finalise** — settling a vote after its deadline: a proposal passes if total votes reach the quorum and votes for exceed votes against, otherwise it fails (01 — Voting). In the treasury, a proposal is finalised when it reaches `Approved` or `Rejected` (06).
- **Funds released** — a grant milestone's amount recorded as released (payment itself is off-chain) (09 — Grants).

## G

- **Grant** — a funding award to a grantee with a total amount, released in stages against verified milestones (09 — Grants).
- **Grantee** — the person (address) receiving a grant (09 — Grants).
- **Grants officer** — the address, set by the owner, that creates grants, adds and verifies milestones, releases funds, and suspends / reinstates / cancels grants (09 — Grants).

## H

- **Holder** — the person (address) a credential (05) or a licence (07) belongs to.
- **Hash** — a fixed-length fingerprint of some data. These contracts store hashes of documents, credentials and records, never the documents themselves, so no personal data goes on-chain.

## I

- **Identity credential** — see **Credential**.
- **Issue / issuance** — creating a record: an assessment (08), a licence (07) or a credential (05).
- **Issuer** — the address that issued a credential (05 — Identity). Only trusted issuers can issue, and the issuer can revoke what it issued.

## L

- **Licence** — the on-chain record of a permit: type, reference id, holder, document hash, issue and expiry times, and status (07 — Licences).
- **Licence type** — a plain label for a licence, e.g. `"drivers"`, `"building"`, `"food-business"` (07 — Licences).
- **Licensing authority** — the address, set by the owner, that issues, renews, revokes, suspends and reinstates licences (07 — Licences).

## M

- **Mark expired** — recording that a credential (05) or licence (07) has passed its expiry time. Anyone can call it once the time has passed.
- **Mark paid** — recording that an approved claim (03) or an approved treasury proposal (06) has been paid off-chain. No funds move in the contract.
- **Milestone** — one stage of a grant: a description, an evidence hash, an amount and a status (09 — Grants). Milestone amounts must sum to no more than the grant total.
- **Multi-sig style** — treasury spending needs a threshold of distinct approver approvals, so no single person can approve a spend alone (unless the threshold is 1) (06 — Treasury).

## N

- **Note hash** — the hash of the auditor's note in an audit entry. The note itself is never stored on-chain (10 — Audit Log).

## O

- **Off-chain** — happening outside the contract: real payments, document storage and proposal execution are all off-chain; the contract only records hashes, ids and statuses.
- **Officer** — the role holder that runs procurement (04 — Procurement) or grants (09 — Grants), set by the owner.
- **Outstanding** — amount due minus amount paid on a tax assessment (08 — Tax).
- **Overdue** — an assessment whose due date has passed without full payment (08 — Tax).
- **Owner** — the address that deployed a contract and can change its role holders (admin, registrar, officer, authority, auditor) and transfer ownership. In 06 — Treasury the owner also pauses and marks proposals paid.

## P

- **Parcel id** — the official parcel / lot identifier for a land title (not a person's address). Each parcel can have only one title (02 — Land Registry).
- **Pause / paused** — halting new state-changing activity while leaving reads open. Every contract in this suite can be paused: by the admin (01, 03), the registrar (02), the officer (04, 09), the owner (05, 06) or the authority / auditor (07, 08, 10).
- **Period** — the period a tax assessment covers, e.g. `"2026-Q3"` (08 — Tax).
- **Procurement** — buying goods or services for the public through competitive tenders (04 — Procurement).
- **Proposal** — in 01 — Voting, a question put to a vote; in 06 — Treasury, a proposed spend. Both carry a status and a lifecycle.
- **Proposer** — the address that created a proposal (01, 06).

## Q

- **Quorum** — the minimum number of votes a voting proposal needs before it can pass (01 — Voting). In the treasury, the same idea is the approvals threshold (06).

## R

- **Receipt hash** — the hash of an off-chain payment receipt recorded with a tax remittance (08 — Tax).
- **Recipient** — a benefit claimant (03), or the payee address of a treasury spending proposal (06).
- **Record hash** — the hash of the off-chain record or document an audit entry refers to (10 — Audit Log).
- **Reference id** — an opaque official reference: for a licence (07), a grant (09), an audit entry (10) or a taxpayer (08 — Tax). Each licence and grant reference id can be used only once.
- **Registrar** — the address, set by the owner, that registers, transfers, encumbers and cancels land titles (02 — Land Registry).
- **Reject / rejected** — turning something down: a benefit claim (03), a treasury proposal (06) or a grant milestone (09). A rejected grant milestone can be resubmitted; a rejected claim or proposal cannot.
- **Reinstate** — switching a suspended licence (07) or grant (09) back to active. A suspended licence can only be reinstated if it has not expired.
- **Remittance** — a recorded tax payment against an assessment: assessment id, payer, amount, receipt hash, payment time (08 — Tax). Overpayment is blocked.
- **Renew** — extending a licence's expiry by extra seconds. Works on active or expired licences (07 — Licences).
- **Require message** — these contracts report failures with `require` text messages (e.g. `"XgoGovVoting: voter not eligible"`), not custom errors.
- **Reveal** — after the bid deadline, a bidder discloses their amount and secret so the contract can check them against the sealed commitment (04 — Procurement).
- **Reveal window** — the time between the bid deadline and the reveal deadline, during which bids must be revealed (04 — Procurement).
- **Revoke** — cancelling a credential (05 — Identity, by issuer, holder or owner) or a licence (07 — Licences, by the authority, with a reason hash).

## S

- **Sealed bid** — a bid whose price is hidden as a hash commitment until the reveal window (04 — Procurement).
- **Secret** — the private value a bidder combines with their amount to make a sealed bid commitment; revealing it proves the amount (04 — Procurement).
- **Specification hash** — the hash of the off-chain tender documents (04 — Procurement).
- **Spending proposal** — a proposed treasury payment: purpose, budget line, document hash, recipient, amount, approval and rejection counts, status (06 — Treasury).
- **Status** — the lifecycle stage of a record: proposals (01: `Active` / `Passed` / `Failed` / `Executed` / `Cancelled`; 06: `Pending` / `Approved` / `Rejected` / `Paid` / `Cancelled`), titles (02: `Active` / `Transferred` / `Encumbered` / `Cancelled`), claims (03: `Submitted` / `Approved` / `Paid` / `Rejected` / `Cancelled`), tenders (04: `Open` / `Closed` / `Awarded` / `Cancelled`), credentials (05: `Valid` / `Revoked` / `Expired`), licences (07: `Active` / `Expired` / `Revoked` / `Suspended`), assessments (08: `Issued` / `Paid` / `Overdue` / `Waived` / `Disputed`), grants (09: `Active` / `Completed` / `Suspended` / `Cancelled`) and milestones (09: `Pending` / `Submitted` / `Verified` / `Released` / `Rejected`).
- **Supersede** — replacing an audit entry with a correction. The old entry stays on-chain, marked superseded (10 — Audit Log).
- **Suspend** — temporarily switching a licence (07) or a grant (09) off. Suspended items can be reinstated, and can also be revoked (licences) or cancelled (grants).

## T

- **Tax authority** — the address, set by the owner, that issues, waives and resolves tax assessments (08 — Tax).
- **Tax type** — a plain label for an assessment, e.g. `"land-levy"`, `"business-levy"`, `"service-fee"` (08 — Tax).
- **Taxpayer** — the person (address) an assessment is issued to (08 — Tax).
- **Tender** — a published call for bids: title, specification hash, budget, bid deadline, reveal deadline, status and winning bid (04 — Procurement).
- **Title** — the on-chain record for one parcel of land: parcel id, document hash, current owner, status, creation and update times (02 — Land Registry).
- **Title history** — the full list of transfers for a title, starting with its first registration (02 — Land Registry).
- **Transfer** — moving a land title to a new owner (02 — Land Registry), or handing contract ownership to a new address (all contracts).
- **Treasury** — the public purse: budgeted spending approved by multiple approvers (06 — Treasury).
- **Trusted issuer** — an address the owner has allowlisted to issue identity credential records (05 — Identity).

## V

- **Verify** — checking a credential hash (05 — Identity): valid only if the record exists, is `Valid`, was issued by a trusted issuer, and is unexpired. Also checking an audit record hash against an expected hash (10 — Audit Log).
- **Vote** — casting one for / against / abstain choice on a proposal. One vote per voter per proposal; every vote counts equally (weight 1) (01 — Voting).

## W

- **Waive** — cancelling a tax assessment without payment, by the authority (08 — Tax). A disputed assessment that is not upheld is also waived.
- **Winning bid** — the lowest revealed bid at or under the tender budget, chosen by the officer when awarding (04 — Procurement).
