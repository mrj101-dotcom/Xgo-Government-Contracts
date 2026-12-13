# 01 — Voting (XgoGovVoting)

- **Contract:** `XgoGovVoting`
- **File:** `contracts/01_XgoGovVoting.sol` (188 lines)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made.

## Purpose in plain English

Public decision-making on-chain. An admin puts a **proposal** to a vote, eligible voters each cast one vote — for, against, or abstain — and after the deadline an admin finalises the result. A proposal passes only if enough people voted (**quorum**) and more voted for than against. The proposal text itself is never stored on-chain; only a hash of it (`descriptionHash`) is recorded.

## Key terms defined

- **Proposal** — a question put to a vote: a title, a hash of the off-chain text, a proposer, a deadline, a quorum, and running vote counts.
- **Quorum** — the minimum number of votes (for + against + abstain) a proposal needs before it can pass. Set per proposal at creation.
- **Eligible voter** — an address on the admin's allowlist. Only eligible voters can vote.
- **Vote choice** — `0` = against, `1` = for, `2` = abstain. One vote per voter per proposal.
- **Proposal status** — `Active`, `Passed`, `Failed`, `Executed`, `Cancelled`.
- **Admin** — the address (set by the owner) that manages voters and proposals.
- **Executed** — a passed proposal marked as carried out. Execution itself happens off-chain and is only recorded here.

## Key functions

| Function | What it does |
|---|---|
| `transferOwnership(newOwner)` | Owner only. Hands ownership to a new address. |
| `setAdmin(newAdmin)` | Owner only. Sets the admin address. |
| `pause()` / `unpause()` | Admin only. Halts / resumes new voting activity; reads stay open. |
| `setVoterEligibility(voter, eligible)` | Admin only. Adds or removes a voter from the eligibility allowlist. |
| `createProposal(title, descriptionHash, durationSeconds, quorumRequired)` | Admin only, when not paused. Creates a proposal and returns its id. Title must be non-empty, duration and quorum must be positive. |
| `vote(proposalId, choice)` | Any eligible voter, when not paused. Casts one vote (0 = against, 1 = for, 2 = abstain) before the deadline; a voter cannot vote twice on the same proposal. |
| `finaliseProposal(proposalId)` | Admin only, after the deadline. Passes the proposal if total votes reach the quorum **and** votes for exceed votes against; otherwise it fails. |
| `markExecuted(proposalId)` | Admin only. Marks a passed proposal as executed (records off-chain execution). |
| `cancelProposal(proposalId)` | Admin only. Cancels an active proposal. |
| `getProposal(proposalId)` (view) | Returns the full proposal record. |
| `totalVotes(proposalId)` (view) | Returns for + against + abstain for a proposal. |

## Key events

- `OwnershipTransferred(previousOwner, newOwner)`
- `AdminChanged(previousAdmin, newAdmin)`
- `Paused(by)` / `Unpaused(by)`
- `VoterEligibilityChanged(voter, eligible)`
- `ProposalCreated(proposalId, proposer, deadline, quorumRequired)`
- `VoteCast(proposalId, voter, choice, weight)` — weight is always 1; every voter counts equally.
- `ProposalFinalised(proposalId, status)`
- `ProposalExecuted(proposalId, executor)`
- `ProposalCancelled(proposalId, canceller)`

## Key errors

This contract uses `require` text messages, not custom errors, e.g. `"XgoGovVoting: voter not eligible"`, `"XgoGovVoting: already voted"`, `"XgoGovVoting: voting closed"`, `"XgoGovVoting: proposal not active"`, `"XgoGovVoting: quorum must be positive"`, `"XgoGovVoting: invalid choice"`, `"XgoGovVoting: proposal not passed"`, `"XgoGovVoting: paused"`, `"XgoGovVoting: zero address"`, `"XgoGovVoting: caller is not owner"`, `"XgoGovVoting: caller is not admin"`.

## Inputs / outputs

- **In:** proposal titles and description hashes, voter addresses, vote choices (0 / 1 / 2).
- **Out:** proposal ids (starting at 1), vote tallies, final statuses. No funds move; no personal data is stored — voters are addresses only.

## Links to other contracts

- **06 — Treasury (`XgoGovTreasury`)** is the spending side of a passed proposal: voting decides, the treasury records the approved spend.
- **10 — Audit Log (`XgoGovAuditLog`)** has a `Voting` entry category, so votes and outcomes can be recorded in the public audit register.
- **05 — Identity (`XgoGovIdentity`)** is a possible source of voter eligibility in a real system, but this contract manages its own allowlist and does not call it.
