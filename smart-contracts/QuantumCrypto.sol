// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import "./DecentraProfile.sol";

contract QuantumCrypto {
    struct KeySet {
        bytes32 merkleRoot;
        uint256 activationBlock;
        bool active;
    }
    
    DecentraProfile public profileContract;
    mapping(uint256 => KeySet) public profileKeySets;
    mapping(bytes32 => bool) public usedSignatures;
    
    event KeySetUpdated(uint256 indexed profileId, bytes32 merkleRoot);
    event KeyRotated(uint256 indexed profileId, bytes32 newMerkleRoot);
    
    constructor(address _profileAddress) {
        profileContract = DecentraProfile(_profileAddress);
    }
    
    function updateKeySet(
        uint256 profileId,
        bytes32 merkleRoot,
        bytes32 r,
        bytes32 s,
        uint8 v
    ) external {
        require(profileContract.ownerOf(profileId) == msg.sender, "Not profile owner");
        require(!profileKeySets[profileId].active, "Key set already active");
        
        // Validate signature using current key
        bytes32 message = keccak256(abi.encodePacked(profileId, merkleRoot));
        address signer = ecrecover(message, v, r, s);
        require(signer == msg.sender, "Invalid signature");
        
        profileKeySets[profileId] = KeySet({
            merkleRoot: merkleRoot,
            activationBlock: block.number,
            active: true
        });
        
        emit KeySetUpdated(profileId, merkleRoot);
    }
    
    function rotateKey(
        uint256 profileId,
        bytes32 newMerkleRoot,
        bytes32[] memory proof,
        uint256 leafIndex
    ) external {
        require(profileContract.ownerOf(profileId) == msg.sender, "Not profile owner");
        KeySet storage keySet = profileKeySets[profileId];
        require(keySet.active, "No active key set");
        
        // Verify proof against current merkle root
        bytes32 leaf = keccak256(abi.encodePacked(msg.sender, newMerkleRoot));
        require(
            MerkleProof.verify(proof, keySet.merkleRoot, leaf),
            "Invalid merkle proof"
        );
        
        // Rotate to new key set
        keySet.merkleRoot = newMerkleRoot;
        keySet.activationBlock = block.number;
        
        emit KeyRotated(profileId, newMerkleRoot);
    }
    
    function verifyQuantumSignature(
        uint256 profileId,
        bytes32 messageHash,
        bytes32[] memory proof,
        uint256 leafIndex
    ) external view returns (bool) {
        KeySet memory keySet = profileKeySets[profileId];
        require(keySet.active, "No active key set");
        
        // Verify the signature proof
        bytes32 leaf = keccak256(abi.encodePacked(messageHash, leafIndex));
        return MerkleProof.verify(proof, keySet.merkleRoot, leaf);
    }
    
    function getCurrentKeySet(uint256 profileId) external view returns (bytes32, uint256) {
        KeySet memory keySet = profileKeySets[profileId];
        require(keySet.active, "No active key set");
        return (keySet.merkleRoot, keySet.activationBlock);
    }
}