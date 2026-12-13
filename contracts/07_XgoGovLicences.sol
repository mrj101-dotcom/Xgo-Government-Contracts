// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoGovLicences
/// @author Xgo
/// @notice Licences / permits issuance, expiry, renewal and revocation.
/// @dev Educational / unaudited demo only. No real funds, no deployment.
///      Holders are identified by address and licence reference only;
///      no personal data (names, ID numbers, addresses) is stored on-chain.
contract XgoGovLicences {
    address public owner;
    address public licensingAuthority;
    bool public paused;

    uint256 public licenceCount;

    enum LicenceStatus {
        Active,
        Expired,
        Revoked,
        Suspended
    }

    struct Licence {
        uint256 id;
        string licenceType; // e.g. "drivers", "building", "food-business"
        string referenceId; // opaque official reference, no personal data
        address holder;
        string documentHash; // hash of the off-chain licence document
        uint256 issuedAt;
        uint256 expiresAt;
        LicenceStatus status;
    }

    mapping(uint256 => Licence) public licences;
    mapping(string => uint256) public licenceIdByReference;
    mapping(address => uint256[]) public licencesByHolder;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AuthorityChanged(address indexed previousAuthority, address indexed newAuthority);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event LicenceIssued(uint256 indexed licenceId, string licenceType, string referenceId, address indexed holder, uint256 expiresAt);
    event LicenceRenewed(uint256 indexed licenceId, uint256 newExpiresAt);
    event LicenceRevoked(uint256 indexed licenceId, address indexed revoker, string reasonHash);
    event LicenceSuspended(uint256 indexed licenceId, address indexed suspender);
    event LicenceReinstated(uint256 indexed licenceId, address indexed reinstater);
    event LicenceExpired(uint256 indexed licenceId);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoGovLicences: caller is not owner");
        _;
    }

    modifier onlyAuthority() {
        require(msg.sender == licensingAuthority || msg.sender == owner, "XgoGovLicences: caller is not authority");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoGovLicences: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
        licensingAuthority = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoGovLicences: zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    function setAuthority(address newAuthority) external onlyOwner {
        require(newAuthority != address(0), "XgoGovLicences: zero address");
        emit AuthorityChanged(licensingAuthority, newAuthority);
        licensingAuthority = newAuthority;
    }

    function pause() external onlyAuthority {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyAuthority {
        paused = false;
        emit Unpaused(msg.sender);
    }

    function issueLicence(
        string calldata licenceType,
        string calldata referenceId,
        address holder,
        string calldata documentHash,
        uint256 validitySeconds
    ) external onlyAuthority whenNotPaused returns (uint256 licenceId) {
        require(bytes(licenceType).length > 0, "XgoGovLicences: empty licence type");
        require(bytes(referenceId).length > 0, "XgoGovLicences: empty reference");
        require(licenceIdByReference[referenceId] == 0, "XgoGovLicences: reference already used");
        require(holder != address(0), "XgoGovLicences: zero address");
        require(validitySeconds > 0, "XgoGovLicences: validity must be positive");
        licenceId = ++licenceCount;
        uint256 expiresAt = block.timestamp + validitySeconds;
        licences[licenceId] = Licence({
            id: licenceId,
            licenceType: licenceType,
            referenceId: referenceId,
            holder: holder,
            documentHash: documentHash,
            issuedAt: block.timestamp,
            expiresAt: expiresAt,
            status: LicenceStatus.Active
        });
        licenceIdByReference[referenceId] = licenceId;
        licencesByHolder[holder].push(licenceId);
        emit LicenceIssued(licenceId, licenceType, referenceId, holder, expiresAt);
    }

    function renewLicence(uint256 licenceId, uint256 additionalSeconds) external onlyAuthority whenNotPaused {
        Licence storage l = licences[licenceId];
        require(l.id != 0, "XgoGovLicences: licence does not exist");
        require(l.status == LicenceStatus.Active || l.status == LicenceStatus.Expired, "XgoGovLicences: licence cannot be renewed");
        require(additionalSeconds > 0, "XgoGovLicences: additional time must be positive");
        uint256 base = l.expiresAt > block.timestamp ? l.expiresAt : block.timestamp;
        l.expiresAt = base + additionalSeconds;
        l.status = LicenceStatus.Active;
        emit LicenceRenewed(licenceId, l.expiresAt);
    }

    function revokeLicence(uint256 licenceId, string calldata reasonHash) external onlyAuthority {
        Licence storage l = licences[licenceId];
        require(l.id != 0, "XgoGovLicences: licence does not exist");
        require(l.status == LicenceStatus.Active || l.status == LicenceStatus.Suspended, "XgoGovLicences: licence cannot be revoked");
        l.status = LicenceStatus.Revoked;
        emit LicenceRevoked(licenceId, msg.sender, reasonHash);
    }

    function suspendLicence(uint256 licenceId) external onlyAuthority {
        Licence storage l = licences[licenceId];
        require(l.status == LicenceStatus.Active, "XgoGovLicences: licence not active");
        l.status = LicenceStatus.Suspended;
        emit LicenceSuspended(licenceId, msg.sender);
    }

    function reinstateLicence(uint256 licenceId) external onlyAuthority {
        Licence storage l = licences[licenceId];
        require(l.status == LicenceStatus.Suspended, "XgoGovLicences: licence not suspended");
        require(block.timestamp <= l.expiresAt, "XgoGovLicences: licence has expired");
        l.status = LicenceStatus.Active;
        emit LicenceReinstated(licenceId, msg.sender);
    }

    /// @notice Mark a licence expired once its expiry time has passed.
    function markExpired(uint256 licenceId) external {
        Licence storage l = licences[licenceId];
        require(l.id != 0, "XgoGovLicences: licence does not exist");
        require(l.status == LicenceStatus.Active, "XgoGovLicences: licence not active");
        require(block.timestamp > l.expiresAt, "XgoGovLicences: not yet expired");
        l.status = LicenceStatus.Expired;
        emit LicenceExpired(licenceId);
    }

    /// @notice Check validity: active status and unexpired.
    function isValid(uint256 licenceId) external view returns (bool) {
        Licence storage l = licences[licenceId];
        return l.id != 0 && l.status == LicenceStatus.Active && block.timestamp <= l.expiresAt;
    }

    function getLicence(uint256 licenceId) external view returns (Licence memory) {
        return licences[licenceId];
    }

    function getHolderLicences(address holder) external view returns (uint256[] memory) {
        return licencesByHolder[holder];
    }
}
