// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoGovTax
/// @author Xgo
/// @notice Simple tax / levy collection and remittance records.
/// @dev Educational / unaudited demo only. No real funds are collected or
///      moved by this contract: amounts are accounting records only, and
///      actual payment happens off-chain. Taxpayers are identified by
///      address and an opaque taxpayer reference only; no personal data,
///      income details or ID numbers are stored on-chain.
contract XgoGovTax {
    address public owner;
    address public taxAuthority;
    bool public paused;

    uint256 public assessmentCount;
    uint256 public remittanceCount;

    enum AssessmentStatus {
        Issued,
        Paid,
        Overdue,
        Waived,
        Disputed
    }

    struct Assessment {
        uint256 id;
        address taxpayer;
        string taxpayerRef; // opaque reference, no personal data
        string taxType; // e.g. "land-levy", "business-levy", "service-fee"
        string period; // e.g. "2026-Q3"
        uint256 amountDue; // accounting amount only, smallest currency unit
        uint256 amountPaid;
        uint256 dueDate;
        AssessmentStatus status;
        uint256 issuedAt;
    }

    struct Remittance {
        uint256 id;
        uint256 assessmentId;
        address payer;
        uint256 amount;
        string receiptHash; // hash of the off-chain payment receipt
        uint256 paidAt;
    }

    mapping(uint256 => Assessment) public assessments;
    mapping(uint256 => Remittance) public remittances;
    mapping(address => uint256[]) public assessmentsByTaxpayer;
    mapping(uint256 => uint256[]) public remittancesByAssessment;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AuthorityChanged(address indexed previousAuthority, address indexed newAuthority);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event AssessmentIssued(uint256 indexed assessmentId, address indexed taxpayer, string taxType, string period, uint256 amountDue, uint256 dueDate);
    event RemittanceRecorded(uint256 indexed remittanceId, uint256 indexed assessmentId, address indexed payer, uint256 amount);
    event AssessmentPaidInFull(uint256 indexed assessmentId);
    event AssessmentMarkedOverdue(uint256 indexed assessmentId);
    event AssessmentWaived(uint256 indexed assessmentId, address indexed waivedBy);
    event AssessmentDisputed(uint256 indexed assessmentId, address indexed disputant);
    event DisputeResolved(uint256 indexed assessmentId, AssessmentStatus status);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoGovTax: caller is not owner");
        _;
    }

    modifier onlyAuthority() {
        require(msg.sender == taxAuthority || msg.sender == owner, "XgoGovTax: caller is not authority");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoGovTax: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        taxAuthority = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoGovTax: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    function setAuthority(address newAuthority) external onlyOwner {
        require(newAuthority != address(0), "XgoGovTax: zero address");
        emit AuthorityChanged(taxAuthority, newAuthority);
        taxAuthority = newAuthority;
    }

    function pause() external onlyAuthority {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyAuthority {
        paused = false;
        emit Unpaused(msg.sender);
    }

    function issueAssessment(
        address taxpayer,
        string calldata taxpayerRef,
        string calldata taxType,
        string calldata period,
        uint256 amountDue,
        uint256 dueDate
    ) external onlyAuthority whenNotPaused returns (uint256 assessmentId) {
        require(taxpayer != address(0), "XgoGovTax: zero address");
        require(amountDue > 0, "XgoGovTax: amount must be positive");
        require(dueDate > block.timestamp, "XgoGovTax: due date must be in future");
        assessmentId = ++assessmentCount;
        assessments[assessmentId] = Assessment({
            id: assessmentId,
            taxpayer: taxpayer,
            taxpayerRef: taxpayerRef,
            taxType: taxType,
            period: period,
            amountDue: amountDue,
            amountPaid: 0,
            dueDate: dueDate,
            status: AssessmentStatus.Issued,
            issuedAt: block.timestamp
        });
        assessmentsByTaxpayer[taxpayer].push(assessmentId);
        emit AssessmentIssued(assessmentId, taxpayer, taxType, period, amountDue, dueDate);
    }

    /// @notice Record an off-chain remittance against an assessment. No funds move here.
    function recordRemittance(uint256 assessmentId, uint256 amount, string calldata receiptHash)
        external
        whenNotPaused
        returns (uint256 remittanceId)
    {
        Assessment storage a = assessments[assessmentId];
        require(a.id != 0, "XgoGovTax: assessment does not exist");
        require(a.status == AssessmentStatus.Issued || a.status == AssessmentStatus.Overdue, "XgoGovTax: assessment not payable");
        require(amount > 0, "XgoGovTax: amount must be positive");
        require(a.amountPaid + amount <= a.amountDue, "XgoGovTax: overpayment");
        remittanceId = ++remittanceCount;
        remittances[remittanceId] = Remittance({
            id: remittanceId,
            assessmentId: assessmentId,
            payer: msg.sender,
            amount: amount,
            receiptHash: receiptHash,
            paidAt: block.timestamp
        });
        remittancesByAssessment[assessmentId].push(remittanceId);
        a.amountPaid += amount;
        emit RemittanceRecorded(remittanceId, assessmentId, msg.sender, amount);
        if (a.amountPaid == a.amountDue) {
            a.status = AssessmentStatus.Paid;
            emit AssessmentPaidInFull(assessmentId);
        }
    }

    function markOverdue(uint256 assessmentId) external onlyAuthority {
        Assessment storage a = assessments[assessmentId];
        require(a.status == AssessmentStatus.Issued, "XgoGovTax: assessment not issued");
        require(block.timestamp > a.dueDate, "XgoGovTax: not yet due");
        a.status = AssessmentStatus.Overdue;
        emit AssessmentMarkedOverdue(assessmentId);
    }

    function waiveAssessment(uint256 assessmentId) external onlyAuthority {
        Assessment storage a = assessments[assessmentId];
        require(a.id != 0, "XgoGovTax: assessment does not exist");
        require(a.status == AssessmentStatus.Issued || a.status == AssessmentStatus.Overdue, "XgoGovTax: assessment cannot be waived");
        a.status = AssessmentStatus.Waived;
        emit AssessmentWaived(assessmentId, msg.sender);
    }

    function disputeAssessment(uint256 assessmentId) external {
        Assessment storage a = assessments[assessmentId];
        require(a.id != 0, "XgoGovTax: assessment does not exist");
        require(msg.sender == a.taxpayer, "XgoGovTax: only taxpayer can dispute");
        require(a.status == AssessmentStatus.Issued || a.status == AssessmentStatus.Overdue, "XgoGovTax: assessment cannot be disputed");
        a.status = AssessmentStatus.Disputed;
        emit AssessmentDisputed(assessmentId, msg.sender);
    }

    function resolveDispute(uint256 assessmentId, bool upheld) external onlyAuthority {
        Assessment storage a = assessments[assessmentId];
        require(a.status == AssessmentStatus.Disputed, "XgoGovTax: assessment not disputed");
        a.status = upheld ? AssessmentStatus.Issued : AssessmentStatus.Waived;
        emit DisputeResolved(assessmentId, a.status);
    }

    function outstanding(uint256 assessmentId) external view returns (uint256) {
        Assessment storage a = assessments[assessmentId];
        return a.amountDue - a.amountPaid;
    }

    function getAssessment(uint256 assessmentId) external view returns (Assessment memory) {
        return assessments[assessmentId];
    }

    function getTaxpayerAssessments(address taxpayer) external view returns (uint256[] memory) {
        return assessmentsByTaxpayer[taxpayer];
    }

    function getAssessmentRemittances(uint256 assessmentId) external view returns (uint256[] memory) {
        return remittancesByAssessment[assessmentId];
    }
}
