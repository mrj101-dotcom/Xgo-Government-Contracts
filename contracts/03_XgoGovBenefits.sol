// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoGovBenefits
/// @author Xgo
/// @notice Benefits / welfare payments distribution with eligibility checks.
/// @dev Educational / unaudited demo only. No real funds are moved by this
///      contract: amounts are recorded in the smallest currency unit as
///      accounting records only, and payouts are claims to be settled
///      off-chain. Recipients are identified by address / case ID only;
///      no personal data is stored on-chain.
contract XgoGovBenefits {
    address public owner;
    address public benefitsAdmin;
    bool public paused;

    uint256 public programCount;
    uint256 public claimCount;

    enum ClaimStatus {
        Submitted,
        Approved,
        Paid,
        Rejected,
        Cancelled
    }

    struct Program {
        uint256 id;
        string name;
        string eligibilityHash; // hash of the off-chain eligibility criteria document
        uint256 benefitAmount; // accounting amount only, smallest currency unit
        uint256 maxClaims;
        uint256 claimsMade;
        bool active;
        uint256 createdAt;
    }

    struct Claim {
        uint256 id;
        uint256 programId;
        address claimant;
        string caseId; // opaque case reference, no personal data
        uint256 amount;
        ClaimStatus status;
        uint256 submittedAt;
        uint256 decidedAt;
    }

    mapping(uint256 => Program) public programs;
    mapping(uint256 => Claim) public claims;
    mapping(address => bool) public eligibleRecipients;
    mapping(uint256 => mapping(address => bool)) public hasClaimed;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AdminChanged(address indexed previousAdmin, address indexed newAdmin);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event RecipientEligibilityChanged(address indexed recipient, bool eligible);
    event ProgramCreated(uint256 indexed programId, string name, uint256 benefitAmount);
    event ProgramDeactivated(uint256 indexed programId);
    event ClaimSubmitted(uint256 indexed claimId, uint256 indexed programId, address indexed claimant, string caseId);
    event ClaimApproved(uint256 indexed claimId, address indexed approver);
    event ClaimPaid(uint256 indexed claimId, uint256 amount);
    event ClaimRejected(uint256 indexed claimId, address indexed rejecter, string reasonHash);
    event ClaimCancelled(uint256 indexed claimId, address indexed canceller);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoGovBenefits: caller is not owner");
        _;
    }

    modifier onlyAdmin() {
        require(msg.sender == benefitsAdmin || msg.sender == owner, "XgoGovBenefits: caller is not admin");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoGovBenefits: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        benefitsAdmin = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoGovBenefits: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    function setAdmin(address newAdmin) external onlyOwner {
        require(newAdmin != address(0), "XgoGovBenefits: zero address");
        emit AdminChanged(benefitsAdmin, newAdmin);
        benefitsAdmin = newAdmin;
    }

    function pause() external onlyAdmin {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyAdmin {
        paused = false;
        emit Unpaused(msg.sender);
    }

    function setRecipientEligibility(address recipient, bool eligible) external onlyAdmin {
        require(recipient != address(0), "XgoGovBenefits: zero address");
        eligibleRecipients[recipient] = eligible;
        emit RecipientEligibilityChanged(recipient, eligible);
    }

    function createProgram(string calldata name, string calldata eligibilityHash, uint256 benefitAmount, uint256 maxClaims)
        external
        onlyAdmin
        whenNotPaused
        returns (uint256 programId)
    {
        require(bytes(name).length > 0, "XgoGovBenefits: empty name");
        require(benefitAmount > 0, "XgoGovBenefits: amount must be positive");
        programId = ++programCount;
        programs[programId] = Program({
            id: programId,
            name: name,
            eligibilityHash: eligibilityHash,
            benefitAmount: benefitAmount,
            maxClaims: maxClaims,
            claimsMade: 0,
            active: true,
            createdAt: block.timestamp
        });
        emit ProgramCreated(programId, name, benefitAmount);
    }

    function deactivateProgram(uint256 programId) external onlyAdmin {
        Program storage p = programs[programId];
        require(p.id != 0, "XgoGovBenefits: program does not exist");
        require(p.active, "XgoGovBenefits: already inactive");
        p.active = false;
        emit ProgramDeactivated(programId);
    }

    /// @notice Submit a benefit claim. One claim per recipient per program.
    function submitClaim(uint256 programId, string calldata caseId) external whenNotPaused returns (uint256 claimId) {
        require(eligibleRecipients[msg.sender], "XgoGovBenefits: recipient not eligible");
        Program storage p = programs[programId];
        require(p.id != 0, "XgoGovBenefits: program does not exist");
        require(p.active, "XgoGovBenefits: program inactive");
        require(p.maxClaims == 0 || p.claimsMade < p.maxClaims, "XgoGovBenefits: program claim cap reached");
        require(!hasClaimed[programId][msg.sender], "XgoGovBenefits: already claimed");
        claimId = ++claimCount;
        claims[claimId] = Claim({
            id: claimId,
            programId: programId,
            claimant: msg.sender,
            caseId: caseId,
            amount: p.benefitAmount,
            status: ClaimStatus.Submitted,
            submittedAt: block.timestamp,
            decidedAt: 0
        });
        hasClaimed[programId][msg.sender] = true;
        p.claimsMade += 1;
        emit ClaimSubmitted(claimId, programId, msg.sender, caseId);
    }

    function approveClaim(uint256 claimId) external onlyAdmin {
        Claim storage c = claims[claimId];
        require(c.id != 0, "XgoGovBenefits: claim does not exist");
        require(c.status == ClaimStatus.Submitted, "XgoGovBenefits: claim not submitted");
        c.status = ClaimStatus.Approved;
        c.decidedAt = block.timestamp;
        emit ClaimApproved(claimId, msg.sender);
    }

    /// @notice Record that an approved claim has been paid off-chain. No funds move here.
    function markClaimPaid(uint256 claimId) external onlyAdmin {
        Claim storage c = claims[claimId];
        require(c.status == ClaimStatus.Approved, "XgoGovBenefits: claim not approved");
        c.status = ClaimStatus.Paid;
        emit ClaimPaid(claimId, c.amount);
    }

    function rejectClaim(uint256 claimId, string calldata reasonHash) external onlyAdmin {
        Claim storage c = claims[claimId];
        require(c.status == ClaimStatus.Submitted, "XgoGovBenefits: claim not submitted");
        c.status = ClaimStatus.Rejected;
        c.decidedAt = block.timestamp;
        emit ClaimRejected(claimId, msg.sender, reasonHash);
    }

    function cancelClaim(uint256 claimId) external {
        Claim storage c = claims[claimId];
        require(c.id != 0, "XgoGovBenefits: claim does not exist");
        require(msg.sender == c.claimant || msg.sender == benefitsAdmin || msg.sender == owner, "XgoGovBenefits: not authorised");
        require(c.status == ClaimStatus.Submitted, "XgoGovBenefits: claim not cancellable");
        c.status = ClaimStatus.Cancelled;
        emit ClaimCancelled(claimId, msg.sender);
    }

    function getClaim(uint256 claimId) external view returns (Claim memory) {
        return claims[claimId];
    }

    function getProgram(uint256 programId) external view returns (Program memory) {
        return programs[programId];
    }
}
