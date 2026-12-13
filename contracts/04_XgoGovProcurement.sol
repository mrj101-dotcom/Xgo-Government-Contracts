// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoGovProcurement
/// @author Xgo
/// @notice Public procurement / tenders: publish tenders, accept sealed bid
///         hashes, reveal bids, and award transparently.
/// @dev Educational / unaudited demo only. No real funds, no deployment.
///      Bid amounts are accounting figures only. Bid contents are committed
///      as hashes until reveal, so competing bidders cannot see each other.
///      No personal data is stored on-chain.
contract XgoGovProcurement {
    address public owner;
    address public procurementOfficer;
    bool public paused;

    uint256 public tenderCount;
    uint256 public bidCount;

    enum TenderStatus {
        Open,
        Closed,
        Awarded,
        Cancelled
    }

    struct Tender {
        uint256 id;
        string title;
        string specificationHash; // hash of the off-chain tender documents
        uint256 budget; // accounting figure only, smallest currency unit
        uint256 bidDeadline;
        uint256 revealDeadline;
        TenderStatus status;
        uint256 winningBidId;
        uint256 createdAt;
    }

    struct Bid {
        uint256 id;
        uint256 tenderId;
        address bidder;
        bytes32 commitment; // keccak256(amount, secret) submitted while sealed
        uint256 amount; // 0 until revealed
        bool revealed;
        uint256 submittedAt;
    }

    mapping(uint256 => Tender) public tenders;
    mapping(uint256 => Bid) public bids;
    mapping(uint256 => uint256[]) public tenderBids;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event OfficerChanged(address indexed previousOfficer, address indexed newOfficer);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event TenderCreated(uint256 indexed tenderId, string title, uint256 budget, uint256 bidDeadline);
    event TenderClosed(uint256 indexed tenderId);
    event TenderCancelled(uint256 indexed tenderId, address indexed canceller);
    event BidSubmitted(uint256 indexed bidId, uint256 indexed tenderId, address indexed bidder);
    event BidRevealed(uint256 indexed bidId, uint256 indexed tenderId, address indexed bidder, uint256 amount);
    event TenderAwarded(uint256 indexed tenderId, uint256 indexed winningBidId, address indexed winner, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoGovProcurement: caller is not owner");
        _;
    }

    modifier onlyOfficer() {
        require(msg.sender == procurementOfficer || msg.sender == owner, "XgoGovProcurement: caller is not officer");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoGovProcurement: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        procurementOfficer = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoGovProcurement: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    function setOfficer(address newOfficer) external onlyOwner {
        require(newOfficer != address(0), "XgoGovProcurement: zero address");
        emit OfficerChanged(procurementOfficer, newOfficer);
        procurementOfficer = newOfficer;
    }

    function pause() external onlyOfficer {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyOfficer {
        paused = false;
        emit Unpaused(msg.sender);
    }

    function createTender(
        string calldata title,
        string calldata specificationHash,
        uint256 budget,
        uint256 bidDurationSeconds,
        uint256 revealDurationSeconds
    ) external onlyOfficer whenNotPaused returns (uint256 tenderId) {
        require(bytes(title).length > 0, "XgoGovProcurement: empty title");
        require(budget > 0, "XgoGovProcurement: budget must be positive");
        require(bidDurationSeconds > 0 && revealDurationSeconds > 0, "XgoGovProcurement: durations must be positive");
        tenderId = ++tenderCount;
        uint256 bidDeadline = block.timestamp + bidDurationSeconds;
        tenders[tenderId] = Tender({
            id: tenderId,
            title: title,
            specificationHash: specificationHash,
            budget: budget,
            bidDeadline: bidDeadline,
            revealDeadline: bidDeadline + revealDurationSeconds,
            status: TenderStatus.Open,
            winningBidId: 0,
            createdAt: block.timestamp
        });
        emit TenderCreated(tenderId, title, budget, bidDeadline);
    }

    /// @notice Submit a sealed bid: commitment = keccak256(abi.encodePacked(amount, secret)).
    function submitBid(uint256 tenderId, bytes32 commitment) external whenNotPaused returns (uint256 bidId) {
        Tender storage t = tenders[tenderId];
        require(t.id != 0, "XgoGovProcurement: tender does not exist");
        require(t.status == TenderStatus.Open, "XgoGovProcurement: tender not open");
        require(block.timestamp <= t.bidDeadline, "XgoGovProcurement: bidding closed");
        bidId = ++bidCount;
        bids[bidId] = Bid({
            id: bidId,
            tenderId: tenderId,
            bidder: msg.sender,
            commitment: commitment,
            amount: 0,
            revealed: false,
            submittedAt: block.timestamp
        });
        tenderBids[tenderId].push(bidId);
        emit BidSubmitted(bidId, tenderId, msg.sender);
    }

    /// @notice Reveal a sealed bid after the bid deadline by disclosing amount and secret.
    function revealBid(uint256 bidId, uint256 amount, bytes32 secret) external whenNotPaused {
        Bid storage b = bids[bidId];
        require(b.id != 0, "XgoGovProcurement: bid does not exist");
        require(msg.sender == b.bidder, "XgoGovProcurement: only bidder can reveal");
        Tender storage t = tenders[b.tenderId];
        require(block.timestamp > t.bidDeadline, "XgoGovProcurement: bidding still open");
        require(block.timestamp <= t.revealDeadline, "XgoGovProcurement: reveal window closed");
        require(!b.revealed, "XgoGovProcurement: already revealed");
        require(keccak256(abi.encodePacked(amount, secret)) == b.commitment, "XgoGovProcurement: commitment mismatch");
        require(amount > 0, "XgoGovProcurement: amount must be positive");
        b.amount = amount;
        b.revealed = true;
        emit BidRevealed(bidId, b.tenderId, msg.sender, amount);
    }

    function closeTender(uint256 tenderId) external onlyOfficer {
        Tender storage t = tenders[tenderId];
        require(t.status == TenderStatus.Open, "XgoGovProcurement: tender not open");
        require(block.timestamp > t.revealDeadline, "XgoGovProcurement: reveal window still open");
        t.status = TenderStatus.Closed;
        emit TenderClosed(tenderId);
    }

    /// @notice Award the tender to the lowest revealed bid at or under budget.
    function awardTender(uint256 tenderId, uint256 winningBidId) external onlyOfficer {
        Tender storage t = tenders[tenderId];
        require(t.status == TenderStatus.Closed, "XgoGovProcurement: tender not closed");
        Bid storage b = bids[winningBidId];
        require(b.tenderId == tenderId, "XgoGovProcurement: bid not for this tender");
        require(b.revealed, "XgoGovProcurement: bid not revealed");
        require(b.amount <= t.budget, "XgoGovProcurement: bid exceeds budget");
        uint256[] storage ids = tenderBids[tenderId];
        for (uint256 i = 0; i < ids.length; i++) {
            Bid storage other = bids[ids[i]];
            if (other.revealed && other.id != winningBidId) {
                require(b.amount <= other.amount, "XgoGovProcurement: a lower bid exists");
            }
        }
        t.status = TenderStatus.Awarded;
        t.winningBidId = winningBidId;
        emit TenderAwarded(tenderId, winningBidId, b.bidder, b.amount);
    }

    function cancelTender(uint256 tenderId) external onlyOfficer {
        Tender storage t = tenders[tenderId];
        require(t.status == TenderStatus.Open || t.status == TenderStatus.Closed, "XgoGovProcurement: tender cannot be cancelled");
        t.status = TenderStatus.Cancelled;
        emit TenderCancelled(tenderId, msg.sender);
    }

    function getTender(uint256 tenderId) external view returns (Tender memory) {
        return tenders[tenderId];
    }

    function getBid(uint256 bidId) external view returns (Bid memory) {
        return bids[bidId];
    }

    function getTenderBids(uint256 tenderId) external view returns (uint256[] memory) {
        return tenderBids[tenderId];
    }
}
