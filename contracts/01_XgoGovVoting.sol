// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoGovVoting
/// @author Xgo
/// @notice On-chain voting and proposals for public decision-making.
/// @dev Educational / unaudited demo only. No real funds, no deployment.
///      Voters are identified by address only; eligibility is managed by
///      an admin allowlist. No personal data is stored on-chain.
contract XgoGovVoting {
    address public owner;
    address public admin;
    bool public paused;

    uint256 public proposalCount;

    enum ProposalStatus {
        Active,
        Passed,
        Failed,
        Executed,
        Cancelled
    }

    struct Proposal {
        uint256 id;
        string title;
        string descriptionHash; // IPFS / document hash only, never raw text of personal data
        address proposer;
        uint256 createdAt;
        uint256 deadline;
        uint256 quorumRequired;
        uint256 votesFor;
        uint256 votesAgainst;
        uint256 votesAbstain;
        ProposalStatus status;
    }

    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;
    mapping(address => bool) public eligibleVoters;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AdminChanged(address indexed previousAdmin, address indexed newAdmin);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event VoterEligibilityChanged(address indexed voter, bool eligible);
    event ProposalCreated(uint256 indexed proposalId, address indexed proposer, uint256 deadline, uint256 quorumRequired);
    event VoteCast(uint256 indexed proposalId, address indexed voter, uint8 choice, uint256 weight);
    event ProposalFinalised(uint256 indexed proposalId, ProposalStatus status);
    event ProposalExecuted(uint256 indexed proposalId, address indexed executor);
    event ProposalCancelled(uint256 indexed proposalId, address indexed canceller);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoGovVoting: caller is not owner");
        _;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin || msg.sender == owner, "XgoGovVoting: caller is not admin");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoGovVoting: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        admin = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoGovVoting: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    function setAdmin(address newAdmin) external onlyOwner {
        require(newAdmin != address(0), "XgoGovVoting: zero address");
        emit AdminChanged(admin, newAdmin);
        admin = newAdmin;
    }

    function pause() external onlyAdmin {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyAdmin {
        paused = false;
        emit Unpaused(msg.sender);
    }

    /// @notice Add or remove a voter from the eligibility allowlist.
    function setVoterEligibility(address voter, bool eligible) external onlyAdmin {
        require(voter != address(0), "XgoGovVoting: zero address");
        eligibleVoters[voter] = eligible;
        emit VoterEligibilityChanged(voter, eligible);
    }

    /// @notice Create a proposal. `descriptionHash` is a hash of the off-chain proposal text.
    function createProposal(
        string calldata title,
        string calldata descriptionHash,
        uint256 durationSeconds,
        uint256 quorumRequired
    ) external onlyAdmin whenNotPaused returns (uint256 proposalId) {
        require(bytes(title).length > 0, "XgoGovVoting: empty title");
        require(durationSeconds > 0, "XgoGovVoting: duration must be positive");
        require(quorumRequired > 0, "XgoGovVoting: quorum must be positive");
        proposalId = ++proposalCount;
        proposals[proposalId] = Proposal({
            id: proposalId,
            title: title,
            descriptionHash: descriptionHash,
            proposer: msg.sender,
            createdAt: block.timestamp,
            deadline: block.timestamp + durationSeconds,
            quorumRequired: quorumRequired,
            votesFor: 0,
            votesAgainst: 0,
            votesAbstain: 0,
            status: ProposalStatus.Active
        });
        emit ProposalCreated(proposalId, msg.sender, block.timestamp + durationSeconds, quorumRequired);
    }

    /// @notice Cast a vote: 0 = against, 1 = for, 2 = abstain. One vote per voter per proposal.
    function vote(uint256 proposalId, uint8 choice) external whenNotPaused {
        require(eligibleVoters[msg.sender], "XgoGovVoting: voter not eligible");
        Proposal storage p = proposals[proposalId];
        require(p.id != 0, "XgoGovVoting: proposal does not exist");
        require(p.status == ProposalStatus.Active, "XgoGovVoting: proposal not active");
        require(block.timestamp <= p.deadline, "XgoGovVoting: voting closed");
        require(!hasVoted[proposalId][msg.sender], "XgoGovVoting: already voted");
        require(choice <= 2, "XgoGovVoting: invalid choice");
        hasVoted[proposalId][msg.sender] = true;
        if (choice == 1) {
            p.votesFor += 1;
        } else if (choice == 0) {
            p.votesAgainst += 1;
        } else {
            p.votesAbstain += 1;
        }
        emit VoteCast(proposalId, msg.sender, choice, 1);
    }

    /// @notice Finalise a proposal after its deadline: pass requires quorum and more for than against.
    function finaliseProposal(uint256 proposalId) external onlyAdmin {
        Proposal storage p = proposals[proposalId];
        require(p.id != 0, "XgoGovVoting: proposal does not exist");
        require(p.status == ProposalStatus.Active, "XgoGovVoting: proposal not active");
        require(block.timestamp > p.deadline, "XgoGovVoting: voting still open");
        uint256 total = p.votesFor + p.votesAgainst + p.votesAbstain;
        if (total >= p.quorumRequired && p.votesFor > p.votesAgainst) {
            p.status = ProposalStatus.Passed;
        } else {
            p.status = ProposalStatus.Failed;
        }
        emit ProposalFinalised(proposalId, p.status);
    }

    /// @notice Mark a passed proposal as executed (off-chain execution is recorded, not performed here).
    function markExecuted(uint256 proposalId) external onlyAdmin {
        Proposal storage p = proposals[proposalId];
        require(p.status == ProposalStatus.Passed, "XgoGovVoting: proposal not passed");
        p.status = ProposalStatus.Executed;
        emit ProposalExecuted(proposalId, msg.sender);
    }

    function cancelProposal(uint256 proposalId) external onlyAdmin {
        Proposal storage p = proposals[proposalId];
        require(p.status == ProposalStatus.Active, "XgoGovVoting: proposal not active");
        p.status = ProposalStatus.Cancelled;
        emit ProposalCancelled(proposalId, msg.sender);
    }

    function getProposal(uint256 proposalId) external view returns (Proposal memory) {
        return proposals[proposalId];
    }

    function totalVotes(uint256 proposalId) external view returns (uint256) {
        Proposal storage p = proposals[proposalId];
        return p.votesFor + p.votesAgainst + p.votesAbstain;
    }
}
