// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoGovTreasury
/// @author Xgo
/// @notice Public treasury: budgeted spending with multi-approver (multi-sig style) approvals.
/// @dev Educational / unaudited demo only. No real funds are held or moved
///      by this contract: amounts are accounting records only, and actual
///      payment happens off-chain once a proposal is approved here.
///      No personal data is stored on-chain.
contract XgoGovTreasury {
    address public owner;
    bool public paused;

    uint256 public proposalCount;
    uint256 public approvalsRequired;

    mapping(address => bool) public approvers;
    uint256 public approverCount;

    enum ProposalStatus {
        Pending,
        Approved,
        Rejected,
        Paid,
        Cancelled
    }

    struct SpendingProposal {
        uint256 id;
        string purpose;
        string budgetLine; // e.g. "health-2026", "roads-q3"
        string documentHash; // hash of the off-chain supporting documents
        address recipient; // payee address only, no personal data
        uint256 amount; // accounting amount only, smallest currency unit
        uint256 approvals;
        uint256 rejections;
        ProposalStatus status;
        address proposer;
        uint256 createdAt;
    }

    mapping(uint256 => SpendingProposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasApproved;
    mapping(uint256 => mapping(address => bool)) public hasRejected;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event ApproverAdded(address indexed approver);
    event ApproverRemoved(address indexed approver);
    event ApprovalsRequiredChanged(uint256 previousRequired, uint256 newRequired);
    event ProposalCreated(uint256 indexed proposalId, address indexed proposer, string budgetLine, uint256 amount);
    event ProposalApproved(uint256 indexed proposalId, address indexed approver, uint256 approvals);
    event ProposalRejected(uint256 indexed proposalId, address indexed rejecter, uint256 rejections);
    event ProposalFinalised(uint256 indexed proposalId, ProposalStatus status);
    event ProposalPaid(uint256 indexed proposalId, address indexed recipient, uint256 amount);
    event ProposalCancelled(uint256 indexed proposalId, address indexed canceller);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoGovTreasury: caller is not owner");
        _;
    }

    modifier onlyApprover() {
        require(approvers[msg.sender], "XgoGovTreasury: caller is not an approver");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoGovTreasury: paused");
        _;
    }

    constructor(uint256 _approvalsRequired) {
        require(_approvalsRequired > 0, "XgoGovTreasury: approvals required must be positive");
        owner = msg.sender;
        approvers[msg.sender] = true;
        approverCount = 1;
        approvalsRequired = _approvalsRequired;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoGovTreasury: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    function pause() external onlyOwner {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyOwner {
        paused = false;
        emit Unpaused(msg.sender);
    }

    function addApprover(address approver) external onlyOwner {
        require(approver != address(0), "XgoGovTreasury: zero address");
        require(!approvers[approver], "XgoGovTreasury: already an approver");
        approvers[approver] = true;
        approverCount += 1;
        emit ApproverAdded(approver);
    }

    function removeApprover(address approver) external onlyOwner {
        require(approvers[approver], "XgoGovTreasury: not an approver");
        require(approverCount > approvalsRequired, "XgoGovTreasury: would drop below required approvals");
        approvers[approver] = false;
        approverCount -= 1;
        emit ApproverRemoved(approver);
    }

    function setApprovalsRequired(uint256 newRequired) external onlyOwner {
        require(newRequired > 0 && newRequired <= approverCount, "XgoGovTreasury: invalid requirement");
        emit ApprovalsRequiredChanged(approvalsRequired, newRequired);
        approvalsRequired = newRequired;
    }

    function createProposal(
        string calldata purpose,
        string calldata budgetLine,
        string calldata documentHash,
        address recipient,
        uint256 amount
    ) external whenNotPaused returns (uint256 proposalId) {
        require(bytes(purpose).length > 0, "XgoGovTreasury: empty purpose");
        require(recipient != address(0), "XgoGovTreasury: zero address");
        require(amount > 0, "XgoGovTreasury: amount must be positive");
        proposalId = ++proposalCount;
        proposals[proposalId] = SpendingProposal({
            id: proposalId,
            purpose: purpose,
            budgetLine: budgetLine,
            documentHash: documentHash,
            recipient: recipient,
            amount: amount,
            approvals: 0,
            rejections: 0,
            status: ProposalStatus.Pending,
            proposer: msg.sender,
            createdAt: block.timestamp
        });
        emit ProposalCreated(proposalId, msg.sender, budgetLine, amount);
    }

    function approveProposal(uint256 proposalId) external onlyApprover whenNotPaused {
        SpendingProposal storage p = proposals[proposalId];
        require(p.id != 0, "XgoGovTreasury: proposal does not exist");
        require(p.status == ProposalStatus.Pending, "XgoGovTreasury: proposal not pending");
        require(!hasApproved[proposalId][msg.sender], "XgoGovTreasury: already approved");
        require(!hasRejected[proposalId][msg.sender], "XgoGovTreasury: already rejected");
        hasApproved[proposalId][msg.sender] = true;
        p.approvals += 1;
        emit ProposalApproved(proposalId, msg.sender, p.approvals);
        if (p.approvals >= approvalsRequired) {
            p.status = ProposalStatus.Approved;
            emit ProposalFinalised(proposalId, ProposalStatus.Approved);
        }
    }

    function rejectProposal(uint256 proposalId) external onlyApprover whenNotPaused {
        SpendingProposal storage p = proposals[proposalId];
        require(p.id != 0, "XgoGovTreasury: proposal does not exist");
        require(p.status == ProposalStatus.Pending, "XgoGovTreasury: proposal not pending");
        require(!hasApproved[proposalId][msg.sender], "XgoGovTreasury: already approved");
        require(!hasRejected[proposalId][msg.sender], "XgoGovTreasury: already rejected");
        hasRejected[proposalId][msg.sender] = true;
        p.rejections += 1;
        emit ProposalRejected(proposalId, msg.sender, p.rejections);
        if (p.rejections > approverCount - approvalsRequired) {
            p.status = ProposalStatus.Rejected;
            emit ProposalFinalised(proposalId, ProposalStatus.Rejected);
        }
    }

    /// @notice Record that an approved proposal has been paid off-chain. No funds move here.
    function markPaid(uint256 proposalId) external onlyOwner {
        SpendingProposal storage p = proposals[proposalId];
        require(p.status == ProposalStatus.Approved, "XgoGovTreasury: proposal not approved");
        p.status = ProposalStatus.Paid;
        emit ProposalPaid(proposalId, p.recipient, p.amount);
    }

    function cancelProposal(uint256 proposalId) external {
        SpendingProposal storage p = proposals[proposalId];
        require(p.id != 0, "XgoGovTreasury: proposal does not exist");
        require(msg.sender == p.proposer || msg.sender == owner, "XgoGovTreasury: not authorised");
        require(p.status == ProposalStatus.Pending, "XgoGovTreasury: proposal not pending");
        p.status = ProposalStatus.Cancelled;
        emit ProposalCancelled(proposalId, msg.sender);
    }

    function getProposal(uint256 proposalId) external view returns (SpendingProposal memory) {
        return proposals[proposalId];
    }
}
