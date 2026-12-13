# 07 — Licences (XgoGovLicences)

- **Contract:** `XgoGovLicences`
- **File:** `contracts/07_XgoGovLicences.sol` (178 lines)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made.

## Purpose in plain English

Licences and permits: issuance, expiry, renewal, revocation. A licensing authority issues a **licence** to a holder for a set validity period, recording a licence type (such as `"drivers"`, `"building"` or `"food-business"`), an opaque official reference id, and a hash of the off-chain licence document. Licences can be **renewed** (extending the expiry), **suspended** and **reinstated**, **revoked**, or **marked expired** once their time has passed. Holders are identified by address and reference only — no names, ID numbers or addresses on-chain.

## Key terms defined

- **Licence** — the on-chain record: licence type, reference id, holder, document hash, issue and expiry times, and status.
- **Licence type** — a plain label such as `"drivers"`, `"building"` or `"food-business"`.
- **Reference id** — an opaque official reference for the licence. Each reference id can be used only once.
- **Document hash** — the hash of the off-chain licence document.
- **Licence status** — `Active`, `Expired`, `Revoked`, `Suspended`.
- **Renew** — extend a licence's expiry by extra seconds. Works on active or expired licences; the new expiry counts from the later of the old expiry and now.
- **Suspend / reinstate** — temporarily switch a licence off and back on. A suspended licence can be reinstated only if it has not yet expired; a suspended licence can also be revoked.
- **Licensing authority** — the address (set by the owner) that issues, renews, revokes, suspends and reinstates licences.

## Key functions

| Function | What it does |
|---|---|
| `transferOwnership(newOwner)` | Owner only. Hands ownership to a new address. |
| `setAuthority(newAuthority)` | Owner only. Sets the licensing authority. |
| `pause()` / `unpause()` | Authority only. Halts / resumes new licence activity; reads stay open. |
| `issueLicence(licenceType, referenceId, holder, documentHash, validitySeconds)` | Authority only, when not paused. Issues a licence and returns its id. The reference id must not have been used before and the validity period must be positive. |
| `renewLicence(licenceId, additionalSeconds)` | Authority only, when not paused. Extends the expiry of an active or expired licence and returns it to active. |
| `revokeLicence(licenceId, reasonHash)` | Authority only. Revokes an active or suspended licence, recording a hash of the reason. |
| `suspendLicence(licenceId)` | Authority only. Suspends an active licence. |
| `reinstateLicence(licenceId)` | Authority only. Reinstates a suspended licence, only if it has not expired. |
| `markExpired(licenceId)` | Anyone, once the expiry time has passed. Marks an active licence as expired. |
| `isValid(licenceId)` (view) | Returns true only if the licence exists, is active, and is unexpired. |
| `getLicence(licenceId)` (view) | Returns the full licence record. |
| `getHolderLicences(holder)` (view) | Returns the list of licence ids belonging to a holder. |

## Key events

- `OwnershipTransferred(previousOwner, newOwner)`
- `AuthorityChanged(previousAuthority, newAuthority)`
- `Paused(by)` / `Unpaused(by)`
- `LicenceIssued(licenceId, licenceType, referenceId, holder, expiresAt)`
- `LicenceRenewed(licenceId, newExpiresAt)`
- `LicenceRevoked(licenceId, revoker, reasonHash)`
- `LicenceSuspended(licenceId, suspender)`
- `LicenceReinstated(licenceId, reinstater)`
- `LicenceExpired(licenceId)`

## Key errors

This contract uses `require` text messages, not custom errors, e.g. `"XgoGovLicences: reference already used"`, `"XgoGovLicences: licence does not exist"`, `"XgoGovLicences: licence cannot be renewed"`, `"XgoGovLicences: licence cannot be revoked"`, `"XgoGovLicences: licence not active"`, `"XgoGovLicences: licence not suspended"`, `"XgoGovLicences: licence has expired"`, `"XgoGovLicences: not yet expired"`, `"XgoGovLicences: empty licence type"`, `"XgoGovLicences: empty reference"`, `"XgoGovLicences: validity must be positive"`, `"XgoGovLicences: additional time must be positive"`, `"XgoGovLicences: caller is not authority"`, `"XgoGovLicences: zero address"`.

## Inputs / outputs

- **In:** licence types, reference ids, holder addresses, document hashes, validity periods.
- **Out:** licence ids (starting at 1), licence records, validity checks, per-holder licence lists. No funds move; no personal data is stored.

## Links to other contracts

- **05 — Identity (`XgoGovIdentity`)** issues verifiable credential records, and `"licence-check"` is one of its example credential types — a credential hash can attest to a licence without revealing it.
- **10 — Audit Log (`XgoGovAuditLog`)** has a `Licences` entry category, so licence issuance, revocation and expiry can be recorded in the public audit register.
- **02 — Land Registry (`XgoGovLandRegistry`)** follows the same pattern (one record per reference, document hash, status lifecycle) for land titles instead of licences.
