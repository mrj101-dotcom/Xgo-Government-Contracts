# 05 — Identity (XgoGovIdentity)

- **Contract:** `XgoGovIdentity`
- **File:** `contracts/05_XgoGovIdentity.sol` (163 lines)
- **Solidity:** `^0.8.20` · Original Xgo code · **UNAUDITED / EDUCATIONAL ONLY** — test on a testnet before any real funds. No deployment made.

## Purpose in plain English

Verifiable identity credentials — hashes only, no personal data on-chain. The owner allowlists **trusted issuers** (for example a government department). A trusted issuer registers only the `keccak256` hash of a person's off-chain credential, together with the holder's address, a credential type (such as `"proof-of-age"`, `"residency"` or `"licence-check"`) and an expiry time (`0` means no expiry). Anyone can then **verify** a credential hash: it is valid only if the record is still valid, was issued by a trusted issuer, and has not expired. The holder, the issuer, or the owner can revoke a credential.

## Key terms defined

- **Credential** — the on-chain record for one off-chain credential: its hash, holder, issuer, type, issue and expiry times, and status.
- **Credential hash** — the `keccak256` hash of the off-chain credential. The credential itself never goes on-chain, so no personal data is stored.
- **Trusted issuer** — an address the owner has allowlisted to issue credential records.
- **Holder** — the person (address) the credential belongs to.
- **Credential type** — a plain label such as `"proof-of-age"`, `"residency"` or `"licence-check"`.
- **Credential status** — `Valid`, `Revoked`, `Expired`.
- **Verify** — checking a credential hash against the record: valid status, trusted issuer, and unexpired.

## Key functions

| Function | What it does |
|---|---|
| `transferOwnership(newOwner)` | Owner only. Hands ownership to a new address. |
| `pause()` / `unpause()` | Owner only (unlike most contracts in this suite, where a role holder pauses). Halts / resumes new credential issuance; reads stay open. |
| `setTrustedIssuer(issuer, trusted)` | Owner only. Adds or removes a trusted issuer. |
| `issueCredential(credentialHash, holder, credentialType, expiresAt)` | Trusted issuer only, when not paused. Registers a credential record and returns its id. The hash must be non-empty and not already registered; expiry must be `0` (no expiry) or in the future. |
| `revokeCredential(credentialId)` | The issuer, the holder, or the owner. Revokes a valid credential. |
| `markExpired(credentialId)` | Anyone, once the expiry time has passed. Marks a valid credential as expired (requires a non-zero expiry). |
| `verifyCredential(credentialHash)` (view) | Returns `(valid, credentialId)`. Valid means: a record exists, its status is `Valid`, its issuer is still trusted, and it is unexpired. An unknown hash returns `(false, 0)`. |
| `getCredential(credentialId)` (view) | Returns the full credential record. |
| `getHolderCredentials(holder)` (view) | Returns the list of credential ids belonging to a holder. |

## Key events

- `OwnershipTransferred(previousOwner, newOwner)`
- `Paused(by)` / `Unpaused(by)`
- `IssuerTrusted(issuer, trusted)`
- `CredentialIssued(credentialId, credentialHash, holder, issuer, credentialType)`
- `CredentialRevoked(credentialId, revoker)`
- `CredentialExpired(credentialId)`

## Key errors

This contract uses `require` text messages, not custom errors, e.g. `"XgoGovIdentity: caller is not a trusted issuer"`, `"XgoGovIdentity: credential hash already registered"`, `"XgoGovIdentity: empty hash"`, `"XgoGovIdentity: expiry must be in future"`, `"XgoGovIdentity: not authorised to revoke"`, `"XgoGovIdentity: credential not valid"`, `"XgoGovIdentity: not yet expired"`, `"XgoGovIdentity: credential does not exist"`, `"XgoGovIdentity: zero address"`, `"XgoGovIdentity: caller is not owner"`.

## Inputs / outputs

- **In:** credential hashes (`bytes32`), holder and issuer addresses, credential types, expiry times.
- **Out:** credential ids (starting at 1), verification results `(valid, credentialId)`, per-holder credential lists. No funds move; no personal data is stored — only hashes.

## Links to other contracts

- **01 — Voting (`XgoGovVoting`)**, **03 — Benefits (`XgoGovBenefits`)** and **07 — Licences (`XgoGovLicences`)** all manage their own eligibility / holder allowlists and do not call this contract; in a real system this contract could be the shared source of verified identity for them.
- **07 — Licences (`XgoGovLicences`)** uses the same hash-only pattern for licence documents, and its example credential type in this contract is `"licence-check"`.
- **10 — Audit Log (`XgoGovAuditLog`)** has an `Identity` entry category, so credential issuance and revocation can be recorded in the public audit register.
