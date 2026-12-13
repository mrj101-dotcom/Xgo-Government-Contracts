# Government Contracts Dictionary — Index

One file per contract, plus one A–Z glossary. All contracts are original Xgo code, **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made. No real funds move in any contract; amounts are accounting records only, and no personal data is stored on-chain (hashes / opaque IDs only).

Contract files live in `~/workspace/government-contracts-xgo/contracts/`. Solidity `^0.8.20` · solc **0.8.26** · 10/10 compile PASS, 0 warnings · **1,967 lines total**.

## The dictionary

| File | Contract | One-line summary |
|---|---|---|
| [01-voting.md](01-voting.md) | `XgoGovVoting` | On-chain voting: eligible voters cast one for / against / abstain vote per proposal; a proposal passes only on quorum plus more for than against. |
| [02-land-registry.md](02-land-registry.md) | `XgoGovLandRegistry` | Land title registry: one title per parcel, transfers kept in a permanent per-title history, titles can be encumbered, cleared or cancelled. |
| [03-benefits.md](03-benefits.md) | `XgoGovBenefits` | Benefits / welfare: admin-run programs with a fixed amount and claim cap; one claim per recipient per program, approved or rejected, paid off-chain. |
| [04-procurement.md](04-procurement.md) | `XgoGovProcurement` | Public procurement: tenders with sealed bids (hash commitments), a reveal window, and award to the lowest revealed bid at or under budget. |
| [05-identity.md](05-identity.md) | `XgoGovIdentity` | Verifiable identity credentials — hashes only, no personal data: trusted issuers register credential hashes, anyone can verify them. |
| [06-treasury.md](06-treasury.md) | `XgoGovTreasury` | Public treasury: budgeted spending proposals approved by a threshold of distinct approvers (multi-sig style), paid off-chain. |
| [07-licences.md](07-licences.md) | `XgoGovLicences` | Licences / permits: issuance with a validity period, renewal, suspension, reinstatement, revocation and expiry. |
| [08-tax.md](08-tax.md) | `XgoGovTax` | Tax / levy records: assessments issued by the authority, remittances recorded against them (overpayment blocked), disputes and waivers. |
| [09-grants.md](09-grants.md) | `XgoGovGrants` | Grants funding: milestones whose amounts sum to at most the grant total, evidence submitted by the grantee, verified by the officer, funds released in stages. |
| [10-audit-log.md](10-audit-log.md) | `XgoGovAuditLog` | Immutable public audit log: append-only entries in one category per contract; corrections supersede, never delete. |
| [glossary-a-z.md](glossary-a-z.md) | — | A–Z glossary of government-contract terms in plain English, for beginners. |

## How the system fits together (short version)

1. **Decide:** proposals are voted on (01) and identity is verified by credential hash (05).
2. **Record:** land titles (02), licences (07) and tax assessments (08) are kept as on-chain records with hashes of the off-chain documents.
3. **Spend:** public money goes out through benefits (03), awarded tenders (04) and grants (09); the treasury (06) budgets and multi-approves each spend, while tax (08) records the money coming in.
4. **Prove it:** every state change emits an event, and the audit log (10) is the suite-wide transparency register — one category per contract — where entries are append-only and corrections supersede rather than delete.

## Notes

- Each entry was written from the actual contract file — function names, events, require messages, statuses and defaults are taken from the code, not invented.
- All ten contracts use `require` text messages (e.g. `"XgoGovVoting: voter not eligible"`) rather than custom errors; each entry says so.
- Every contract has an owner plus a role holder (admin / registrar / officer / authority / auditor / approver set) and is pausable; pausing halts new state-changing activity while leaving reads open.
- No contract is `payable` and none holds or moves real funds; all amounts are accounting records in the smallest currency unit, settled off-chain.
- Source files: `contracts/01_XgoGovVoting.sol` through `contracts/10_XgoGovAuditLog.sol`. See the suite [`README.md`](../README.md) and [`INDEX.md`](../INDEX.md) for the full function and event index and compile results.
