© 2026 Joel Garland / Xgo — All rights reserved. Do not copy, redistribute or use commercially without permission.

# Xgo Government Smart Contracts Suite

A suite of **10 original Solidity smart contracts** covering real government use cases in a transparent, auditable way — voting, land registry, benefits, procurement, identity, treasury, licences, tax, grants, and a public audit log.

> **Status: unaudited / educational only. Testnet first. No mainnet deployment.**
> No real funds are held or moved by any contract in this suite. Amounts are
> accounting records only; actual payment happens off-chain. No personal data
> is stored on-chain — only hashes, opaque references and addresses.

## Contracts

| # | Contract | File | Purpose |
|---|----------|------|---------|
| 01 | `XgoGovVoting` | `contracts/01_XgoGovVoting.sol` | On-chain voting / proposals with eligibility, quorum and deadlines |
| 02 | `XgoGovLandRegistry` | `contracts/02_XgoGovLandRegistry.sol` | Land title registry, ownership transfer, full title history |
| 03 | `XgoGovBenefits` | `contracts/03_XgoGovBenefits.sol` | Benefits / welfare distribution with eligibility checks |
| 04 | `XgoGovProcurement` | `contracts/04_XgoGovProcurement.sol` | Public procurement / tenders, sealed bids, award |
| 05 | `XgoGovIdentity` | `contracts/05_XgoGovIdentity.sol` | Verifiable identity credentials — hashes only, no personal data |
| 06 | `XgoGovTreasury` | `contracts/06_XgoGovTreasury.sol` | Public treasury, budgeted spending, multi-approver approvals |
| 07 | `XgoGovLicences` | `contracts/07_XgoGovLicences.sol` | Licences / permits: issuance, expiry, renewal, revocation |
| 08 | `XgoGovTax` | `contracts/08_XgoGovTax.sol` | Simple tax / levy collection and remittance records |
| 09 | `XgoGovGrants` | `contracts/09_XgoGovGrants.sol` | Grants funding, milestones, staged release of funds |
| 10 | `XgoGovAuditLog` | `contracts/10_XgoGovAuditLog.sol` | Immutable public audit log / transparency register |

See [`INDEX.md`](INDEX.md) for a per-contract function and event index.

## Design principles

- **Original contracts only** — written from scratch for this suite, no copied code, no external dependencies (no OpenZeppelin imports; ownership and pausing are implemented inline in each contract).
- **Solidity `^0.8.20`**, compile-checked clean with **solc 0.8.26** (10/10 pass, 0 warnings).
- **NatSpec** on every contract and on every public/external function that needs explanation.
- **Events for every state change** — every mutation emits an event so all activity is publicly auditable.
- **Access control** — each contract has an owner plus a role holder (admin / registrar / officer / authority / auditor / approver set) with explicit modifiers.
- **Pausable where sensible** — all contracts except `XgoGovIdentity` (owner-pausable) and `XgoGovAuditLog` (auditor-pausable) expose `pause()` / `unpause()`; pausing halts new state-changing activity while leaving reads open.
- **No real personal data on-chain** — names, addresses, ID numbers and document contents are never stored. Only `keccak256` / document hashes, opaque case/reference IDs and wallet addresses appear on-chain.
- **No real funds, no deployment** — contracts are `payable`-free; there is no `receive`/`fallback` that accepts value, and no deployment script is included.

## How each contract works (short version)

- **01 Voting** — admin allowlists eligible voters; proposals carry a deadline and a quorum; one vote per voter (for / against / abstain); after the deadline an admin finalises (passed needs quorum + more for than against) and a passed proposal can be marked executed.
- **02 LandRegistry** — registrar registers a title per parcel ID with a deed hash; transfers append to a permanent per-title history; titles can be encumbered, cleared, or cancelled.
- **03 Benefits** — admin creates benefit programs (amount + claim cap) and allowlists recipients; a recipient submits one claim per program; admin approves/rejects; approved claims are marked paid (off-chain settlement recorded on-chain).
- **04 Procurement** — officer publishes a tender with budget and bid/reveal windows; bidders submit a sealed `keccak256(amount, secret)` commitment, reveal after bidding closes, and the officer awards the lowest revealed bid at or under budget.
- **05 Identity** — owner allowlists trusted issuers; issuers register only the hash of an off-chain credential; holders/issuers/owner can revoke; `verifyCredential(hash)` checks validity, trusted issuer and expiry.
- **06 Treasury** — owner manages an approver set and an approvals-required threshold; spending proposals need that many distinct approver approvals (multi-sig style); rejected proposals fail once they can no longer reach quorum; approved proposals are marked paid off-chain.
- **07 Licences** — authority issues licences with a validity period and document hash; licences can be renewed, suspended, reinstated, revoked, or marked expired.
- **08 Tax** — authority issues assessments (taxpayer, type, period, amount due, due date); remittances are recorded against them (no funds move on-chain); assessments can be marked overdue, waived, disputed and dispute-resolved.
- **09 Grants** — officer creates a grant and adds milestones whose amounts sum to at most the grant total; the grantee submits evidence hashes per milestone; the officer verifies/rejects; verified milestones are released (recorded) and the grant completes when fully released.
- **10 AuditLog** — auditor records append-only entries (category, reference, record hash, note hash); entries can never be edited or deleted — corrections are new entries that supersede an earlier one, which stays on-chain; `verifyRecord` checks a stored hash.

## Compile

Requires solc **0.8.26**. A static binary is kept at `.bin/solc` (downloaded from the official ethereum/solidity v0.8.26 release).

```bash
# compile one contract
./.bin/solc --bin --optimize -o /tmp/gov-out contracts/01_XgoGovVoting.sol

# compile all contracts
for f in contracts/*.sol; do ./.bin/solc --bin --optimize -o /tmp/gov-out "$f"; done
```

### Compile results (solc 0.8.26, verified 14 Dec 2026)

| Contract | Result | Lines |
|---|--------|:---:|
| 01 XgoGovVoting | ✅ PASS, 0 warnings | 188 |
| 02 XgoGovLandRegistry | ✅ PASS, 0 warnings | 187 |
| 03 XgoGovBenefits | ✅ PASS, 0 warnings | 211 |
| 04 XgoGovProcurement | ✅ PASS, 0 warnings | 214 |
| 05 XgoGovIdentity | ✅ PASS, 0 warnings | 163 |
| 06 XgoGovTreasury | ✅ PASS, 0 warnings | 198 |
| 07 XgoGovLicences | ✅ PASS, 0 warnings | 178 |
| 08 XgoGovTax | ✅ PASS, 0 warnings | 214 |
| 09 XgoGovGrants | ✅ PASS, 0 warnings | 250 |
| 10 XgoGovAuditLog | ✅ PASS, 0 warnings | 164 |
| **Total** | **10 / 10 PASS** | **1,967** |

One fix was needed during development: `reference` is a reserved keyword in solc 0.8.26, so the struct field / parameter named `reference` in contracts 07, 09 and 10 was renamed to `referenceId`. No other changes were required.

## Safety & limits

- **Unaudited, educational only.** Do not use in production or with real funds, real personal data, or real government records without a professional security audit, legal review, and privacy review.
- **Testnet first.** Any future testing must be on a testnet with test funds only. No mainnet deployment.
- **Not published** to GitHub or Gumroad.
- Amounts in these contracts are denominated in the smallest currency unit as accounting figures only. Nothing here collects, holds, or transfers value.
- Off-chain documents referenced by hash (proposal text, title deeds, tender specs, credentials, receipts, evidence) must be stored and governed separately; the hash on-chain only proves what was recorded, not that the document itself is lawful or accurate.

## File list

```
government-contracts-xgo/
├── README.md
├── INDEX.md
├── .bin/
│   └── solc            # solc 0.8.26 static binary (build tool only)
└── contracts/
    ├── 01_XgoGovVoting.sol
    ├── 02_XgoGovLandRegistry.sol
    ├── 03_XgoGovBenefits.sol
    ├── 04_XgoGovProcurement.sol
    ├── 05_XgoGovIdentity.sol
    ├── 06_XgoGovTreasury.sol
    ├── 07_XgoGovLicences.sol
    ├── 08_XgoGovTax.sol
    ├── 09_XgoGovGrants.sol
    └── 10_XgoGovAuditLog.sol
```

## Licence

MIT — see the `SPDX-License-Identifier: MIT` header in each contract.

## Contribute

Want to help add to this project? See [CONTRIBUTING.md](CONTRIBUTING.md). Contributions are welcome via pull request and are licensed to Joel Garland / Xgo — see CONTRIBUTING.md for details.
