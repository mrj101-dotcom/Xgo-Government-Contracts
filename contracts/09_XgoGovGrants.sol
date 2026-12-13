// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoGovGrants
/// @author Xgo
/// @notice Grants funding with milestones and staged release of funds.
/// @dev Educational / unaudited demo only. No real funds are held or moved
///      by this contract: amounts are accounting records only, and actual
///      payment happens off-chain once a milestone is verified here.
///      Grantees are identified by address and grant reference only;
///      no personal data is stored on-chain.
contract XgoGovGrants {
    address public owner;
    address public grantsOfficer;
    bool public paused;

    uint256 public grantCount;

    enum GrantStatus {
        Active,
        Completed,
        Suspended,
        Cancelled
    }

    enum MilestoneStatus {
        Pending,
        Submitted,
        Verified,
        Released,
        Rejected
    }

    struct Milestone {
        string description;
        string evidenceHash; // hash of the off-chain milestone evidence
        uint256 amount; // accounting amount only, smallest currency unit
        MilestoneStatus status;
        uint256 submittedAt;
        uint256 verifiedAt;
    }

    struct Grant {
        uint256 id;
        string title;
        string referenceId;
        address grantee;
        uint256 totalAmount;
        uint256 releasedAmount;
        GrantStatus status;
        uint256 createdAt;
    }

    mapping(uint256 => Grant) public grants;
    mapping(uint256 => Milestone[]) public milestones;
    mapping(string => uint256) public grantIdByReference;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event OfficerChanged(address indexed previousOfficer, address indexed newOfficer);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event GrantCreated(uint256 indexed grantId, string title, string referenceId, address indexed grantee, uint256 totalAmount);
    event MilestoneAdded(uint256 indexed grantId, uint256 indexed milestoneIndex, uint256 amount);
    event MilestoneSubmitted(uint256 indexed grantId, uint256 indexed milestoneIndex, string evidenceHash);
    event MilestoneVerified(uint256 indexed grantId, uint256 indexed milestoneIndex, address indexed verifier);
    event MilestoneRejected(uint256 indexed grantId, uint256 indexed milestoneIndex, string reasonHash);
    event FundsReleased(uint256 indexed grantId, uint256 indexed milestoneIndex, address indexed grantee, uint256 amount);
    event GrantCompleted(uint256 indexed grantId);
    event GrantSuspended(uint256 indexed grantId, address indexed suspender);
    event GrantReinstated(uint256 indexed grantId, address indexed reinstater);
    event GrantCancelled(uint256 indexed grantId, address indexed canceller);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoGovGrants: caller is not owner");
        _;
    }

    modifier onlyOfficer() {
        require(msg.sender == grantsOfficer || msg.sender == owner, "XgoGovGrants: caller is not officer");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoGovGrants: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        grantsOfficer = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoGovGrants: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    function setOfficer(address newOfficer) external onlyOwner {
        require(newOfficer != address(0), "XgoGovGrants: zero address");
        emit OfficerChanged(grantsOfficer, newOfficer);
        grantsOfficer = newOfficer;
    }

    function pause() external onlyOfficer {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyOfficer {
        paused = false;
        emit Unpaused(msg.sender);
    }

    function createGrant(string calldata title, string calldata referenceId, address grantee, uint256 totalAmount)
        external
        onlyOfficer
        whenNotPaused
        returns (uint256 grantId)
    {
        require(bytes(title).length > 0, "XgoGovGrants: empty title");
        require(bytes(referenceId).length > 0, "XgoGovGrants: empty reference");
        require(grantIdByReference[referenceId] == 0, "XgoGovGrants: reference already used");
        require(grantee != address(0), "XgoGovGrants: zero address");
        require(totalAmount > 0, "XgoGovGrants: amount must be positive");
        grantId = ++grantCount;
        grants[grantId] = Grant({
            id: grantId,
            title: title,
            referenceId: referenceId,
            grantee: grantee,
            totalAmount: totalAmount,
            releasedAmount: 0,
            status: GrantStatus.Active,
            createdAt: block.timestamp
        });
        grantIdByReference[referenceId] = grantId;
        emit GrantCreated(grantId, title, referenceId, grantee, totalAmount);
    }

    /// @notice Add a milestone. Milestone amounts must sum to no more than the grant total.
    function addMilestone(uint256 grantId, string calldata description, uint256 amount) external onlyOfficer whenNotPaused {
        Grant storage g = grants[grantId];
        require(g.id != 0, "XgoGovGrants: grant does not exist");
        require(g.status == GrantStatus.Active, "XgoGovGrants: grant not active");
        require(amount > 0, "XgoGovGrants: amount must be positive");
        uint256 allocated = 0;
        Milestone[] storage ms = milestones[grantId];
        for (uint256 i = 0; i < ms.length; i++) {
            allocated += ms[i].amount;
        }
        require(allocated + amount <= g.totalAmount, "XgoGovGrants: milestones exceed grant total");
        uint256 index = ms.length;
        ms.push(
            Milestone({
                description: description,
                evidenceHash: "",
                amount: amount,
                status: MilestoneStatus.Pending,
                submittedAt: 0,
                verifiedAt: 0
            })
        );
        emit MilestoneAdded(grantId, index, amount);
    }

    function submitMilestone(uint256 grantId, uint256 milestoneIndex, string calldata evidenceHash) external whenNotPaused {
        Grant storage g = grants[grantId];
        require(g.id != 0, "XgoGovGrants: grant does not exist");
        require(msg.sender == g.grantee, "XgoGovGrants: only grantee can submit");
        require(g.status == GrantStatus.Active, "XgoGovGrants: grant not active");
        Milestone storage m = milestones[grantId][milestoneIndex];
        require(m.status == MilestoneStatus.Pending || m.status == MilestoneStatus.Rejected, "XgoGovGrants: milestone not submittable");
        m.evidenceHash = evidenceHash;
        m.status = MilestoneStatus.Submitted;
        m.submittedAt = block.timestamp;
        emit MilestoneSubmitted(grantId, milestoneIndex, evidenceHash);
    }

    function verifyMilestone(uint256 grantId, uint256 milestoneIndex) external onlyOfficer {
        Milestone storage m = milestones[grantId][milestoneIndex];
        require(m.status == MilestoneStatus.Submitted, "XgoGovGrants: milestone not submitted");
        m.status = MilestoneStatus.Verified;
        m.verifiedAt = block.timestamp;
        emit MilestoneVerified(grantId, milestoneIndex, msg.sender);
    }

    function rejectMilestone(uint256 grantId, uint256 milestoneIndex, string calldata reasonHash) external onlyOfficer {
        Milestone storage m = milestones[grantId][milestoneIndex];
        require(m.status == MilestoneStatus.Submitted, "XgoGovGrants: milestone not submitted");
        m.status = MilestoneStatus.Rejected;
        emit MilestoneRejected(grantId, milestoneIndex, reasonHash);
    }

    /// @notice Record release of funds for a verified milestone. No funds move here; payment is off-chain.
    function releaseMilestoneFunds(uint256 grantId, uint256 milestoneIndex) external onlyOfficer {
        Grant storage g = grants[grantId];
        require(g.status == GrantStatus.Active, "XgoGovGrants: grant not active");
        Milestone storage m = milestones[grantId][milestoneIndex];
        require(m.status == MilestoneStatus.Verified, "XgoGovGrants: milestone not verified");
        m.status = MilestoneStatus.Released;
        g.releasedAmount += m.amount;
        emit FundsReleased(grantId, milestoneIndex, g.grantee, m.amount);
        bool allReleased = true;
        Milestone[] storage ms = milestones[grantId];
        for (uint256 i = 0; i < ms.length; i++) {
            if (ms[i].status != MilestoneStatus.Released) {
                allReleased = false;
                break;
            }
        }
        if (allReleased && ms.length > 0 && g.releasedAmount == g.totalAmount) {
            g.status = GrantStatus.Completed;
            emit GrantCompleted(grantId);
        }
    }

    function suspendGrant(uint256 grantId) external onlyOfficer {
        Grant storage g = grants[grantId];
        require(g.status == GrantStatus.Active, "XgoGovGrants: grant not active");
        g.status = GrantStatus.Suspended;
        emit GrantSuspended(grantId, msg.sender);
    }

    function reinstateGrant(uint256 grantId) external onlyOfficer {
        Grant storage g = grants[grantId];
        require(g.status == GrantStatus.Suspended, "XgoGovGrants: grant not suspended");
        g.status = GrantStatus.Active;
        emit GrantReinstated(grantId, msg.sender);
    }

    function cancelGrant(uint256 grantId) external onlyOfficer {
        Grant storage g = grants[grantId];
        require(g.status == GrantStatus.Active || g.status == GrantStatus.Suspended, "XgoGovGrants: grant cannot be cancelled");
        g.status = GrantStatus.Cancelled;
        emit GrantCancelled(grantId, msg.sender);
    }

    function getGrant(uint256 grantId) external view returns (Grant memory) {
        return grants[grantId];
    }

    function getMilestones(uint256 grantId) external view returns (Milestone[] memory) {
        return milestones[grantId];
    }

    function milestoneCount(uint256 grantId) external view returns (uint256) {
        return milestones[grantId].length;
    }
}
