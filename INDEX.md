© 2026 Joel Garland / Xgo — All rights reserved. Do not copy, redistribute or use commercially without permission.

# Xgo Government Smart Contracts Suite — Index

Solidity `^0.8.20` · solc **0.8.26** · 10/10 compile PASS, 0 warnings · **1,967 lines total**
Unaudited / educational only · testnet first · no mainnet deployment · no real funds · no personal data on-chain (hashes / opaque IDs only).

## 01 — XgoGovVoting — `contracts/01_XgoGovVoting.sol` — 188 lines

On-chain voting / proposals with eligibility, quorum and deadlines.

| Functions | |
|---|---|
| `transferOwnership(address)` | owner only |
| `setAdmin(address)` | owner only |
| `pause()` / `unpause()` | admin only |
| `setVoterEligibility(address, bool)` | admin only |
| `createProposal(title, descriptionHash, durationSeconds, quorumRequired)` | admin only → proposal id |
| `vote(proposalId, choice)` | eligible voter only; 0 = against, 1 = for, 2 = abstain; one vote each |
| `finaliseProposal(proposalId)` | admin only, after deadline; Passed needs quorum + for > against |
| `markExecuted(proposalId)` | admin only, passed proposals |
| `cancelProposal(proposalId)` | admin only, active proposals |
| `getProposal(proposalId)` / `totalVotes(proposalId)` | view |

Events: `OwnershipTransferred`, `AdminChanged`, `Paused`, `Unpaused`, `VoterEligibilityChanged`, `ProposalCreated`, `VoteCast`, `ProposalFinalised`, `ProposalExecuted`, `ProposalCancelled`.

## 02 — XgoGovLandRegistry — `contracts/02_XgoGovLandRegistry.sol` — 187 lines

Land title registry, ownership transfer, full title history.

| Functions | |
|---|---|
| `transferOwnership(address)` | owner only |
| `setRegistrar(address)` | owner only |
| `pause()` / `unpause()` | registrar only |
| `registerTitle(parcelId, documentHash, initialOwner)` | registrar only → title id; one title per parcel |
| `transferTitle(titleId, newOwner, documentHash)` | registrar only; appends to title history |
| `encumberTitle(titleId)` / `clearEncumbrance(titleId)` | registrar only |
| `cancelTitle(titleId)` | registrar only |
| `updateTitleDocument(titleId, documentHash)` | registrar only |
| `getTitle(titleId)` / `getTitleHistory(titleId)` / `historyLength(titleId)` | view |

Events: `OwnershipTransferred`, `RegistrarChanged`, `Paused`, `Unpaused`, `TitleRegistered`, `TitleTransferred`, `TitleEncumbered`, `TitleEncumbranceCleared`, `TitleCancelled`, `TitleDocumentUpdated`.

## 03 — XgoGovBenefits — `contracts/03_XgoGovBenefits.sol` — 211 lines

Benefits / welfare payments distribution with eligibility checks (accounting records only — no funds move).

| Functions | |
|---|---|
| `transferOwnership(address)` | owner only |
| `setAdmin(address)` | owner only |
| `pause()` / `unpause()` | admin only |
| `setRecipientEligibility(address, bool)` | admin only |
| `createProgram(name, eligibilityHash, benefitAmount, maxClaims)` | admin only → program id |
| `deactivateProgram(programId)` | admin only |
| `submitClaim(programId, caseId)` | eligible recipient only; one claim per program |
| `approveClaim(claimId)` / `rejectClaim(claimId, reasonHash)` | admin only |
| `markClaimPaid(claimId)` | admin only; records off-chain payment |
| `cancelClaim(claimId)` | claimant, admin or owner; submitted claims only |
| `getClaim(claimId)` / `getProgram(programId)` | view |

Events: `OwnershipTransferred`, `AdminChanged`, `Paused`, `Unpaused`, `RecipientEligibilityChanged`, `ProgramCreated`, `ProgramDeactivated`, `ClaimSubmitted`, `ClaimApproved`, `ClaimPaid`, `ClaimRejected`, `ClaimCancelled`.

## 04 — XgoGovProcurement — `contracts/04_XgoGovProcurement.sol` — 214 lines

Public procurement / tenders, sealed bids, award to the lowest revealed bid at or under budget.

| Functions | |
|---|---|
| `transferOwnership(address)` | owner only |
| `setOfficer(address)` | owner only |
| `pause()` / `unpause()` | officer only |
| `createTender(title, specificationHash, budget, bidDurationSeconds, revealDurationSeconds)` | officer only → tender id |
| `submitBid(tenderId, commitment)` | anyone, while open; commitment = `keccak256(amount, secret)` |
| `revealBid(bidId, amount, secret)` | bidder only, in the reveal window |
| `closeTender(tenderId)` | officer only, after reveal window |
| `awardTender(tenderId, winningBidId)` | officer only; lowest revealed bid ≤ budget |
| `cancelTender(tenderId)` | officer only |
| `getTender(tenderId)` / `getBid(bidId)` / `getTenderBids(tenderId)` | view |

Events: `OwnershipTransferred`, `OfficerChanged`, `Paused`, `Unpaused`, `TenderCreated`, `TenderClosed`, `TenderCancelled`, `BidSubmitted`, `BidRevealed`, `TenderAwarded`.

## 05 — XgoGovIdentity — `contracts/05_XgoGovIdentity.sol` — 163 lines

Verifiable identity credentials — hashes only, no personal data on-chain.

| Functions | |
|---|---|
| `transferOwnership(address)` | owner only |
| `pause()` / `unpause()` | owner only |
| `setTrustedIssuer(address, bool)` | owner only |
| `issueCredential(credentialHash, holder, credentialType, expiresAt)` | trusted issuer only → credential id |
| `revokeCredential(credentialId)` | issuer, holder or owner |
| `markExpired(credentialId)` | anyone, after expiry time |
| `verifyCredential(credentialHash)` | view → `(valid, credentialId)`; checks status, trusted issuer, expiry |
| `getCredential(credentialId)` / `getHolderCredentials(holder)` | view |

Events: `OwnershipTransferred`, `Paused`, `Unpaused`, `IssuerTrusted`, `CredentialIssued`, `CredentialRevoked`, `CredentialExpired`.

## 06 — XgoGovTreasury — `contracts/06_XgoGovTreasury.sol` — 198 lines

Public treasury, budgeted spending, multi-approver (multi-sig style) approvals.

| Functions | |
|---|---|
| `transferOwnership(address)` | owner only |
| `pause()` / `unpause()` | owner only |
| `addApprover(address)` / `removeApprover(address)` | owner only |
| `setApprovalsRequired(uint256)` | owner only; ≤ approver count |
| `createProposal(purpose, budgetLine, documentHash, recipient, amount)` | anyone → proposal id |
| `approveProposal(proposalId)` | approver only; reaches Approved at threshold |
| `rejectProposal(proposalId)` | approver only; fails once quorum is unreachable |
| `markPaid(proposalId)` | owner only; records off-chain payment |
| `cancelProposal(proposalId)` | proposer or owner; pending proposals only |
| `getProposal(proposalId)` | view |

Events: `OwnershipTransferred`, `Paused`, `Unpaused`, `ApproverAdded`, `ApproverRemoved`, `ApprovalsRequiredChanged`, `ProposalCreated`, `ProposalApproved`, `ProposalRejected`, `ProposalFinalised`, `ProposalPaid`, `ProposalCancelled`.

## 07 — XgoGovLicences — `contracts/07_XgoGovLicences.sol` — 178 lines

Licences / permits issuance, expiry, renewal, revocation.

| Functions | |
|---|---|
| `transferOwnership(address)` | owner only |
| `setAuthority(address)` | owner only |
| `pause()` / `unpause()` | authority only |
| `issueLicence(licenceType, referenceId, holder, documentHash, validitySeconds)` | authority only → licence id |
| `renewLicence(licenceId, additionalSeconds)` | authority only; active or expired licences |
| `revokeLicence(licenceId, reasonHash)` | authority only |
| `suspendLicence(licenceId)` / `reinstateLicence(licenceId)` | authority only |
| `markExpired(licenceId)` | anyone, after expiry time |
| `isValid(licenceId)` | view → active and unexpired |
| `getLicence(licenceId)` / `getHolderLicences(holder)` | view |

Events: `OwnershipTransferred`, `AuthorityChanged`, `Paused`, `Unpaused`, `LicenceIssued`, `LicenceRenewed`, `LicenceRevoked`, `LicenceSuspended`, `LicenceReinstated`, `LicenceExpired`.

## 08 — XgoGovTax — `contracts/08_XgoGovTax.sol` — 214 lines

Simple tax / levy collection and remittance records (accounting records only — no funds move).

| Functions | |
|---|---|
| `transferOwnership(address)` | owner only |
| `setAuthority(address)` | owner only |
| `pause()` / `unpause()` | authority only |
| `issueAssessment(taxpayer, taxpayerRef, taxType, period, amountDue, dueDate)` | authority only → assessment id |
| `recordRemittance(assessmentId, amount, receiptHash)` | anyone; records off-chain payment; blocks overpayment |
| `markOverdue(assessmentId)` | authority only, after due date |
| `waiveAssessment(assessmentId)` | authority only |
| `disputeAssessment(assessmentId)` | taxpayer only |
| `resolveDispute(assessmentId, upheld)` | authority only |
| `outstanding(assessmentId)` | view → amount due minus paid |
| `getAssessment(assessmentId)` / `getTaxpayerAssessments(taxpayer)` / `getAssessmentRemittances(assessmentId)` | view |

Events: `OwnershipTransferred`, `AuthorityChanged`, `Paused`, `Unpaused`, `AssessmentIssued`, `RemittanceRecorded`, `AssessmentPaidInFull`, `AssessmentMarkedOverdue`, `AssessmentWaived`, `AssessmentDisputed`, `DisputeResolved`.

## 09 — XgoGovGrants — `contracts/09_XgoGovGrants.sol` — 250 lines

Grants funding, milestones, staged release of funds (recorded only — payment is off-chain).

| Functions | |
|---|---|
| `transferOwnership(address)` | owner only |
| `setOfficer(address)` | owner only |
| `pause()` / `unpause()` | officer only |
| `createGrant(title, referenceId, grantee, totalAmount)` | officer only → grant id |
| `addMilestone(grantId, description, amount)` | officer only; milestone amounts ≤ grant total |
| `submitMilestone(grantId, milestoneIndex, evidenceHash)` | grantee only |
| `verifyMilestone(grantId, milestoneIndex)` / `rejectMilestone(grantId, milestoneIndex, reasonHash)` | officer only |
| `releaseMilestoneFunds(grantId, milestoneIndex)` | officer only; completes grant when fully released |
| `suspendGrant(grantId)` / `reinstateGrant(grantId)` / `cancelGrant(grantId)` | officer only |
| `getGrant(grantId)` / `getMilestones(grantId)` / `milestoneCount(grantId)` | view |

Events: `OwnershipTransferred`, `OfficerChanged`, `Paused`, `Unpaused`, `GrantCreated`, `MilestoneAdded`, `MilestoneSubmitted`, `MilestoneVerified`, `MilestoneRejected`, `FundsReleased`, `GrantCompleted`, `GrantSuspended`, `GrantReinstated`, `GrantCancelled`.

## 10 — XgoGovAuditLog — `contracts/10_XgoGovAuditLog.sol` — 164 lines

Immutable public audit log / transparency register. Entries are append-only; corrections supersede, never delete.

| Functions | |
|---|---|
| `transferOwnership(address)` | owner only |
| `setAuditor(address)` | owner only |
| `pause()` / `unpause()` | auditor only |
| `recordEntry(category, referenceId, recordHash, noteHash)` | auditor only → entry id |
| `recordCorrection(supersedesId, category, referenceId, recordHash, noteHash)` | auditor only; original entry stays on-chain |
| `verifyRecord(entryId, expectedRecordHash)` | view → hash match |
| `getEntry(entryId)` / `getEntriesByCategory(category)` / `isSuperseded(entryId)` | view |

Events: `OwnershipTransferred`, `AuditorChanged`, `Paused`, `Unpaused`, `EntryRecorded`, `EntrySuperseded`.

Categories: `General`, `Voting`, `LandRegistry`, `Benefits`, `Procurement`, `Identity`, `Treasury`, `Licences`, `Tax`, `Grants` — one per contract in this suite.

## Totals

| | |
|---|---|
| Contracts | 10 |
| Total lines (contracts only) | 1,967 |
| Compile | solc 0.8.26 — 10/10 PASS, 0 warnings |
| External dependencies | none |
| Deployment scripts | none (no deployment) |
| Published to GitHub / Gumroad | no |
