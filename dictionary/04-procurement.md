# 04 — Procurement (XgoGovProcurement)

- **Contract:** `XgoGovProcurement`
- **File:** `contracts/04_XgoGovProcurement.sol` (214 lines)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made.

## Purpose in plain English

Public procurement: tenders with **sealed bids**. An officer publishes a **tender** (what is wanted, a budget, and two time windows — one for bidding, one for revealing). Bidders submit only a hash commitment of their price, so nobody can see anyone else's bid while bidding is open. After bidding closes, each bidder **reveals** their amount and secret; the commitment is checked against the hash. The officer then awards the tender to the **lowest revealed bid at or under budget**. Bid amounts are accounting figures only; no funds move.

## Key terms defined

- **Tender** — a published call for bids: title, specification hash, budget, bid deadline, reveal deadline, status, and the winning bid id.
- **Specification hash** — the hash of the off-chain tender documents.
- **Budget** — the maximum amount the tender can be awarded for (accounting figure, smallest currency unit).
- **Bid / sealed bid** — a bidder's price, hidden as a commitment while bidding is open.
- **Commitment** — `keccak256(abi.encodePacked(amount, secret))`, submitted with the bid. The secret keeps the amount hidden until reveal.
- **Reveal** — after the bid deadline, the bidder discloses the amount and secret; the contract re-hashes them and checks they match the commitment.
- **Tender status** — `Open`, `Closed`, `Awarded`, `Cancelled`.
- **Procurement officer** — the address (set by the owner) that publishes, closes, awards and cancels tenders.

## Key functions

| Function | What it does |
|---|---|
| `transferOwnership(newOwner)` | Owner only. Hands ownership to a new address. |
| `setOfficer(newOfficer)` | Owner only. Sets the procurement officer. |
| `pause()` / `unpause()` | Officer only. Halts / resumes new bids; reads stay open. |
| `createTender(title, specificationHash, budget, bidDurationSeconds, revealDurationSeconds)` | Officer only, when not paused. Publishes a tender and returns its id. The bid deadline is now + bid duration; the reveal deadline is the bid deadline + reveal duration. |
| `submitBid(tenderId, commitment)` | Anyone, while the tender is open and before the bid deadline. Submits a sealed bid commitment and returns the bid id. The amount is recorded as 0 until revealed. |
| `revealBid(bidId, amount, secret)` | The bidder only, in the reveal window (after the bid deadline, before the reveal deadline). Checks the hash matches the commitment and the amount is positive, then records the amount and marks the bid revealed. |
| `closeTender(tenderId)` | Officer only, after the reveal window has passed. Moves an open tender to closed. |
| `awardTender(tenderId, winningBidId)` | Officer only. Awards a closed tender to a revealed bid at or under budget. The contract checks every other revealed bid: the winner must be the lowest (no lower revealed bid may exist). |
| `cancelTender(tenderId)` | Officer only. Cancels an open or closed tender. |
| `getTender(tenderId)` (view) | Returns the full tender record. |
| `getBid(bidId)` (view) | Returns the full bid record. |
| `getTenderBids(tenderId)` (view) | Returns the list of bid ids for a tender. |

## Key events

- `OwnershipTransferred(previousOwner, newOwner)`
- `OfficerChanged(previousOfficer, newOfficer)`
- `Paused(by)` / `Unpaused(by)`
- `TenderCreated(tenderId, title, budget, bidDeadline)`
- `TenderClosed(tenderId)`
- `TenderCancelled(tenderId, canceller)`
- `BidSubmitted(bidId, tenderId, bidder)`
- `BidRevealed(bidId, tenderId, bidder, amount)`
- `TenderAwarded(tenderId, winningBidId, winner, amount)`

## Key errors

This contract uses `require` text messages, not custom errors, e.g. `"XgoGovProcurement: commitment mismatch"`, `"XgoGovProcurement: bidding closed"`, `"XgoGovProcurement: reveal window closed"`, `"XgoGovProcurement: bid not revealed"`, `"XgoGovProcurement: bid exceeds budget"`, `"XgoGovProcurement: a lower bid exists"`, `"XgoGovProcurement: bid not for this tender"`, `"XgoGovProcurement: only bidder can reveal"`, `"XgoGovProcurement: already revealed"`, `"XgoGovProcurement: tender not open"`, `"XgoGovProcurement: tender not closed"`, `"XgoGovProcurement: tender cannot be cancelled"`, `"XgoGovProcurement: durations must be positive"`, `"XgoGovProcurement: zero address"`.

## Inputs / outputs

- **In:** tender titles and specification hashes, budgets, bid/reveal durations, bid commitments (`keccak256(amount, secret)`), revealed amounts and secrets.
- **Out:** tender and bid ids (starting at 1), revealed bid amounts, the awarded winner and amount. No funds move; no personal data is stored.

## Links to other contracts

- **06 — Treasury (`XgoGovTreasury`)** is where the awarded amount is budgeted and approved for payment; this contract decides who wins, the treasury records the spend.
- **10 — Audit Log (`XgoGovAuditLog`)** has a `Procurement` entry category, so tender creation and awards can be recorded in the public audit register.
- **09 — Grants (`XgoGovGrants`)** is the other side of public money going out — grants are awarded by an officer without bidding, while procurement is awarded by competitive sealed bids.
