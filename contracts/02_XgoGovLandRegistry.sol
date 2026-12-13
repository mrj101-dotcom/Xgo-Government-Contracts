// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoGovLandRegistry
/// @author Xgo
/// @notice Land title registry: titles, ownership transfer and full title history.
/// @dev Educational / unaudited demo only. No real funds, no deployment.
///      Only title IDs and document hashes are stored on-chain; no personal
///      data (names, addresses, ID numbers) is stored on-chain.
contract XgoGovLandRegistry {
    address public owner;
    address public registrar;
    bool public paused;

    uint256 public titleCount;

    enum TitleStatus {
        Active,
        Transferred,
        Encumbered,
        Cancelled
    }

    struct Title {
        uint256 id;
        string parcelId; // official parcel / lot identifier, not a person's address
        string documentHash; // hash of the off-chain title deed
        address currentOwner;
        TitleStatus status;
        uint256 createdAt;
        uint256 updatedAt;
    }

    struct TransferRecord {
        address from;
        address to;
        uint256 timestamp;
        string documentHash;
    }

    mapping(uint256 => Title) public titles;
    mapping(string => uint256) public titleIdByParcel;
    mapping(uint256 => TransferRecord[]) public titleHistory;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event RegistrarChanged(address indexed previousRegistrar, address indexed newRegistrar);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event TitleRegistered(uint256 indexed titleId, string parcelId, address indexed initialOwner);
    event TitleTransferred(uint256 indexed titleId, address indexed from, address indexed to);
    event TitleEncumbered(uint256 indexed titleId, address indexed by);
    event TitleEncumbranceCleared(uint256 indexed titleId, address indexed by);
    event TitleCancelled(uint256 indexed titleId, address indexed by);
    event TitleDocumentUpdated(uint256 indexed titleId, string documentHash);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoGovLandRegistry: caller is not owner");
        _;
    }

    modifier onlyRegistrar() {
        require(msg.sender == registrar || msg.sender == owner, "XgoGovLandRegistry: caller is not registrar");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoGovLandRegistry: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        registrar = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoGovLandRegistry: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    function setRegistrar(address newRegistrar) external onlyOwner {
        require(newRegistrar != address(0), "XgoGovLandRegistry: zero address");
        emit RegistrarChanged(registrar, newRegistrar);
        registrar = newRegistrar;
    }

    function pause() external onlyRegistrar {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyRegistrar {
        paused = false;
        emit Unpaused(msg.sender);
    }

    /// @notice Register a new land title for a parcel that has no title yet.
    function registerTitle(string calldata parcelId, string calldata documentHash, address initialOwner)
        external
        onlyRegistrar
        whenNotPaused
        returns (uint256 titleId)
    {
        require(bytes(parcelId).length > 0, "XgoGovLandRegistry: empty parcel id");
        require(titleIdByParcel[parcelId] == 0, "XgoGovLandRegistry: parcel already titled");
        require(initialOwner != address(0), "XgoGovLandRegistry: zero address");
        titleId = ++titleCount;
        titles[titleId] = Title({
            id: titleId,
            parcelId: parcelId,
            documentHash: documentHash,
            currentOwner: initialOwner,
            status: TitleStatus.Active,
            createdAt: block.timestamp,
            updatedAt: block.timestamp
        });
        titleIdByParcel[parcelId] = titleId;
        titleHistory[titleId].push(
            TransferRecord({from: address(0), to: initialOwner, timestamp: block.timestamp, documentHash: documentHash})
        );
        emit TitleRegistered(titleId, parcelId, initialOwner);
    }

    /// @notice Transfer a title to a new owner. Only the current owner (via registrar) may initiate.
    function transferTitle(uint256 titleId, address newOwner, string calldata documentHash) external onlyRegistrar whenNotPaused {
        Title storage t = titles[titleId];
        require(t.id != 0, "XgoGovLandRegistry: title does not exist");
        require(t.status == TitleStatus.Active, "XgoGovLandRegistry: title not transferable");
        require(newOwner != address(0), "XgoGovLandRegistry: zero address");
        require(newOwner != t.currentOwner, "XgoGovLandRegistry: same owner");
        address previousOwner = t.currentOwner;
        t.currentOwner = newOwner;
        t.documentHash = documentHash;
        t.updatedAt = block.timestamp;
        titleHistory[titleId].push(
            TransferRecord({from: previousOwner, to: newOwner, timestamp: block.timestamp, documentHash: documentHash})
        );
        emit TitleTransferred(titleId, previousOwner, newOwner);
    }

    function encumberTitle(uint256 titleId) external onlyRegistrar {
        Title storage t = titles[titleId];
        require(t.id != 0, "XgoGovLandRegistry: title does not exist");
        require(t.status == TitleStatus.Active, "XgoGovLandRegistry: title not active");
        t.status = TitleStatus.Encumbered;
        t.updatedAt = block.timestamp;
        emit TitleEncumbered(titleId, msg.sender);
    }

    function clearEncumbrance(uint256 titleId) external onlyRegistrar {
        Title storage t = titles[titleId];
        require(t.status == TitleStatus.Encumbered, "XgoGovLandRegistry: title not encumbered");
        t.status = TitleStatus.Active;
        t.updatedAt = block.timestamp;
        emit TitleEncumbranceCleared(titleId, msg.sender);
    }

    function cancelTitle(uint256 titleId) external onlyRegistrar {
        Title storage t = titles[titleId];
        require(t.id != 0, "XgoGovLandRegistry: title does not exist");
        require(t.status != TitleStatus.Cancelled, "XgoGovLandRegistry: already cancelled");
        t.status = TitleStatus.Cancelled;
        t.updatedAt = block.timestamp;
        emit TitleCancelled(titleId, msg.sender);
    }

    function updateTitleDocument(uint256 titleId, string calldata documentHash) external onlyRegistrar {
        Title storage t = titles[titleId];
        require(t.id != 0, "XgoGovLandRegistry: title does not exist");
        t.documentHash = documentHash;
        t.updatedAt = block.timestamp;
        emit TitleDocumentUpdated(titleId, documentHash);
    }

    function getTitle(uint256 titleId) external view returns (Title memory) {
        return titles[titleId];
    }

    function getTitleHistory(uint256 titleId) external view returns (TransferRecord[] memory) {
        return titleHistory[titleId];
    }

    function historyLength(uint256 titleId) external view returns (uint256) {
        return titleHistory[titleId].length;
    }
}
