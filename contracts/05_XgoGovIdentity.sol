// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title XgoGovIdentity
/// @author Xgo
/// @notice Verifiable identity credentials: hashes only, no personal data on-chain.
/// @dev Educational / unaudited demo only. No real funds, no deployment.
///      Only keccak256 hashes of off-chain credentials are stored. Issuers
///      are allowlisted by the owner. Holders can revoke their own credential
///      record; issuers can revoke credentials they issued.
contract XgoGovIdentity {
    address public owner;
    bool public paused;

    uint256 public credentialCount;

    enum CredentialStatus {
        Valid,
        Revoked,
        Expired
    }

    struct Credential {
        uint256 id;
        bytes32 credentialHash; // hash of the off-chain credential, never the credential itself
        address holder;
        address issuer;
        string credentialType; // e.g. "proof-of-age", "residency", "licence-check"
        uint256 issuedAt;
        uint256 expiresAt; // 0 = no expiry
        CredentialStatus status;
    }

    mapping(uint256 => Credential) public credentials;
    mapping(address => bool) public trustedIssuers;
    mapping(bytes32 => uint256) public credentialIdByHash;
    mapping(address => uint256[]) public credentialsByHolder;

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event Paused(address indexed by);
    event Unpaused(address indexed by);
    event IssuerTrusted(address indexed issuer, bool trusted);
    event CredentialIssued(uint256 indexed credentialId, bytes32 indexed credentialHash, address indexed holder, address issuer, string credentialType);
    event CredentialRevoked(uint256 indexed credentialId, address indexed revoker);
    event CredentialExpired(uint256 indexed credentialId);

    modifier onlyOwner() {
        require(msg.sender == owner, "XgoGovIdentity: caller is not owner");
        _;
    }

    modifier onlyTrustedIssuer() {
        require(trustedIssuers[msg.sender], "XgoGovIdentity: caller is not a trusted issuer");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "XgoGovIdentity: paused");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "XgoGovIdentity: zero address");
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

    function setTrustedIssuer(address issuer, bool trusted) external onlyOwner {
        require(issuer != address(0), "XgoGovIdentity: zero address");
        trustedIssuers[issuer] = trusted;
        emit IssuerTrusted(issuer, trusted);
    }

    /// @notice Issue a credential record for a hash only. The credential itself stays off-chain.
    function issueCredential(bytes32 credentialHash, address holder, string calldata credentialType, uint256 expiresAt)
        external
        onlyTrustedIssuer
        whenNotPaused
        returns (uint256 credentialId)
    {
        require(credentialHash != bytes32(0), "XgoGovIdentity: empty hash");
        require(holder != address(0), "XgoGovIdentity: zero address");
        require(credentialIdByHash[credentialHash] == 0, "XgoGovIdentity: credential hash already registered");
        require(expiresAt == 0 || expiresAt > block.timestamp, "XgoGovIdentity: expiry must be in future");
        credentialId = ++credentialCount;
        credentials[credentialId] = Credential({
            id: credentialId,
            credentialHash: credentialHash,
            holder: holder,
            issuer: msg.sender,
            credentialType: credentialType,
            issuedAt: block.timestamp,
            expiresAt: expiresAt,
            status: CredentialStatus.Valid
        });
        credentialIdByHash[credentialHash] = credentialId;
        credentialsByHolder[holder].push(credentialId);
        emit CredentialIssued(credentialId, credentialHash, holder, msg.sender, credentialType);
    }

    function revokeCredential(uint256 credentialId) external {
        Credential storage c = credentials[credentialId];
        require(c.id != 0, "XgoGovIdentity: credential does not exist");
        require(
            msg.sender == c.issuer || msg.sender == c.holder || msg.sender == owner,
            "XgoGovIdentity: not authorised to revoke"
        );
        require(c.status == CredentialStatus.Valid, "XgoGovIdentity: credential not valid");
        c.status = CredentialStatus.Revoked;
        emit CredentialRevoked(credentialId, msg.sender);
    }

    /// @notice Mark a credential expired once its expiry time has passed.
    function markExpired(uint256 credentialId) external {
        Credential storage c = credentials[credentialId];
        require(c.id != 0, "XgoGovIdentity: credential does not exist");
        require(c.status == CredentialStatus.Valid, "XgoGovIdentity: credential not valid");
        require(c.expiresAt != 0 && block.timestamp > c.expiresAt, "XgoGovIdentity: not yet expired");
        c.status = CredentialStatus.Expired;
        emit CredentialExpired(credentialId);
    }

    /// @notice Verify a credential hash: valid, issued by a trusted issuer, unexpired.
    function verifyCredential(bytes32 credentialHash) external view returns (bool valid, uint256 credentialId) {
        credentialId = credentialIdByHash[credentialHash];
        if (credentialId == 0) {
            return (false, 0);
        }
        Credential storage c = credentials[credentialId];
        if (c.status != CredentialStatus.Valid) {
            return (false, credentialId);
        }
        if (!trustedIssuers[c.issuer]) {
            return (false, credentialId);
        }
        if (c.expiresAt != 0 && block.timestamp > c.expiresAt) {
            return (false, credentialId);
        }
        return (true, credentialId);
    }

    function getCredential(uint256 credentialId) external view returns (Credential memory) {
        return credentials[credentialId];
    }

    function getHolderCredentials(address holder) external view returns (uint256[] memory) {
        return credentialsByHolder[holder];
    }
}
