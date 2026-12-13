// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoGovAuditLog
/// @author Xgo
/// @notice Immutable public audit log / transparency register.
/// @dev Educational / unaudited demo only. No real funds, no deployment.
///      Entries are append-only: once recorded, an entry can never be
///      edited or deleted, only superseded by a later entry that references
///      it. Only hashes and references are stored; no personal data on-chain.
contract XgoGovAuditLog {
    address public owner;
    address public auditor;
    bool public paused;

    uint256 public entryCount;

    enum EntryCategory {
        General,
        Voting,
        LandRegistry,
        Benefits,
        Procurement,
        Identity,
        Treasury,
        Licences,
        Tax,
        Grants
    }

    struct Entry {
        uint256 id;
        EntryCategory category;
        string referenceId; // opaque reference to the record being audited
        string recordHash; // hash of the off-chain record / document
        string noteHash; // hash of the auditor's note, never the note itself
        address recorder;
        uint256 timestamp;
        uint256 supersedesId; // 0 if this entry does not supersede another
    }

    mapping(uint256 => Entry) public entries;
    mapping(uint256 => bool) public superseded;
    mapping(EntryCategory => uint256[]) public entriesByCategory;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AuditorChanged(address indexed previousAuditor, address indexed newAuditor);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event EntryRecorded(uint256 indexed entryId, EntryCategory indexed category, string referenceId, address indexed recorder);
    event EntrySuperseded(uint256 indexed entryId, uint256 indexed supersededBy);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoGovAuditLog: caller is not owner");
        _;
    }

    modifier onlyAuditor() {
        require(msg.sender == auditor || msg.sender == owner, "XgoGovAuditLog: caller is not auditor");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoGovAuditLog: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        auditor = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoGovAuditLog: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    function setAuditor(address newAuditor) external onlyOwner {
        require(newAuditor != address(0), "XgoGovAuditLog: zero address");
        emit AuditorChanged(auditor, newAuditor);
        auditor = newAuditor;
    }

    function pause() external onlyAuditor {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyAuditor {
        paused = false;
        emit Unpaused(msg.sender);
    }

    /// @notice Record an immutable audit entry. Entries can never be edited or deleted.
    function recordEntry(EntryCategory category, string calldata referenceId, string calldata recordHash, string calldata noteHash)
        external
        onlyAuditor
        whenNotPaused
        returns (uint256 entryId)
    {
        require(bytes(referenceId).length > 0, "XgoGovAuditLog: empty reference");
        require(bytes(recordHash).length > 0, "XgoGovAuditLog: empty record hash");
        entryId = ++entryCount;
        entries[entryId] = Entry({
            id: entryId,
            category: category,
            referenceId: referenceId,
            recordHash: recordHash,
            noteHash: noteHash,
            recorder: msg.sender,
            timestamp: block.timestamp,
            supersedesId: 0
        });
        entriesByCategory[category].push(entryId);
        emit EntryRecorded(entryId, category, referenceId, msg.sender);
    }

    /// @notice Record a correction entry that supersedes an earlier entry. The original stays on-chain.
    function recordCorrection(
        uint256 supersedesId,
        EntryCategory category,
        string calldata referenceId,
        string calldata recordHash,
        string calldata noteHash
    ) external onlyAuditor whenNotPaused returns (uint256 entryId) {
        require(supersedesId != 0 && supersedesId <= entryCount, "XgoGovAuditLog: entry to supersede does not exist");
        require(!superseded[supersedesId], "XgoGovAuditLog: entry already superseded");
        entryId = ++entryCount;
        entries[entryId] = Entry({
            id: entryId,
            category: category,
            referenceId: referenceId,
            recordHash: recordHash,
            noteHash: noteHash,
            recorder: msg.sender,
            timestamp: block.timestamp,
            supersedesId: supersedesId
        });
        entriesByCategory[category].push(entryId);
        superseded[supersedesId] = true;
        emit EntryRecorded(entryId, category, referenceId, msg.sender);
        emit EntrySuperseded(supersedesId, entryId);
    }

    /// @notice Verify that a stored record hash matches an expected hash for an entry.
    function verifyRecord(uint256 entryId, string calldata expectedRecordHash) external view returns (bool) {
        Entry storage e = entries[entryId];
        require(e.id != 0, "XgoGovAuditLog: entry does not exist");
        return keccak256(bytes(e.recordHash)) == keccak256(bytes(expectedRecordHash));
    }

    function getEntry(uint256 entryId) external view returns (Entry memory) {
        return entries[entryId];
    }

    function getEntriesByCategory(EntryCategory category) external view returns (uint256[] memory) {
        return entriesByCategory[category];
    }

    function isSuperseded(uint256 entryId) external view returns (bool) {
        return superseded[entryId];
    }
}
