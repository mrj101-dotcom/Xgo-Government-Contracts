# 02 — Land Registry (XgoGovLandRegistry)

- **Contract:** `XgoGovLandRegistry`
- **File:** `contracts/02_XgoGovLandRegistry.sol` (187 lines)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made.

## Purpose in plain English

A public register of **land titles**. A registrar records one title per parcel of land, with a hash of the off-chain title deed. Titles can be transferred to a new owner, and every transfer is kept in a permanent per-title history. A title can also be **encumbered** (a claim or restriction noted against it), have the encumbrance cleared, or be cancelled. Only title ids and document hashes go on-chain — no names, addresses or ID numbers.

## Key terms defined

- **Title** — the on-chain record for one parcel: parcel id, document hash, current owner, status, creation and update times.
- **Parcel id** — the official parcel / lot identifier (not a person's address). Each parcel can have only one title.
- **Document hash** — the hash of the off-chain title deed. The deed itself is stored off-chain; the hash proves what was recorded.
- **Title status** — `Active`, `Transferred`, `Encumbered`, `Cancelled`.
- **Encumbrance** — a restriction or claim noted against a title. An encumbered title cannot be transferred until the encumbrance is cleared.
- **Title history** — the full list of transfers for a title, starting with its first registration (from address `0x0` to the initial owner).
- **Registrar** — the address (set by the owner) that registers, transfers, encumbers and cancels titles.

## Key functions

| Function | What it does |
|---|---|
| `transferOwnership(newOwner)` | Owner only. Hands ownership to a new address. |
| `setRegistrar(newRegistrar)` | Owner only. Sets the registrar address. |
| `pause()` / `unpause()` | Registrar only. Halts / resumes new registry activity; reads stay open. |
| `registerTitle(parcelId, documentHash, initialOwner)` | Registrar only, when not paused. Registers a new title and returns its id. Fails if the parcel already has a title. The first history entry is recorded (from `0x0` to the initial owner). |
| `transferTitle(titleId, newOwner, documentHash)` | Registrar only, when not paused. Transfers an active title to a new owner (who must differ from the current owner) and appends the transfer to the title history. |
| `encumberTitle(titleId)` | Registrar only. Marks an active title as encumbered. |
| `clearEncumbrance(titleId)` | Registrar only. Returns an encumbered title to active. |
| `cancelTitle(titleId)` | Registrar only. Cancels a title (any status except already cancelled). |
| `updateTitleDocument(titleId, documentHash)` | Registrar only. Replaces the stored deed hash for a title. |
| `getTitle(titleId)` (view) | Returns the full title record. |
| `getTitleHistory(titleId)` (view) | Returns the full list of transfer records for a title. |
| `historyLength(titleId)` (view) | Returns how many history entries a title has. |

## Key events

- `OwnershipTransferred(previousOwner, newOwner)`
- `RegistrarChanged(previousRegistrar, newRegistrar)`
- `Paused(by)` / `Unpaused(by)`
- `TitleRegistered(titleId, parcelId, initialOwner)`
- `TitleTransferred(titleId, from, to)`
- `TitleEncumbered(titleId, by)` / `TitleEncumbranceCleared(titleId, by)`
- `TitleCancelled(titleId, by)`
- `TitleDocumentUpdated(titleId, documentHash)`

## Key errors

This contract uses `require` text messages, not custom errors, e.g. `"XgoGovLandRegistry: parcel already titled"`, `"XgoGovLandRegistry: title does not exist"`, `"XgoGovLandRegistry: title not transferable"`, `"XgoGovLandRegistry: title not active"`, `"XgoGovLandRegistry: title not encumbered"`, `"XgoGovLandRegistry: already cancelled"`, `"XgoGovLandRegistry: same owner"`, `"XgoGovLandRegistry: empty parcel id"`, `"XgoGovLandRegistry: caller is not registrar"`, `"XgoGovLandRegistry: zero address"`.

## Inputs / outputs

- **In:** parcel ids, deed document hashes, owner addresses.
- **Out:** title ids (starting at 1), title records, full transfer histories. No funds move; no personal data is stored.

## Links to other contracts

- **08 — Tax (`XgoGovTax`)** can levy against land (its example tax types include `"land-levy"`); a title's owner address is the taxpayer address used there.
- **10 — Audit Log (`XgoGovAuditLog`)** has a `LandRegistry` entry category, so title registrations and transfers can be recorded in the public audit register.
- **05 — Identity (`XgoGovIdentity`)** is not called by this contract; title ownership is by address only.
