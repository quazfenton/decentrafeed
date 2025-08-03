// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./DecentraProfile.sol";
import "./AttentionToken.sol";

contract DecentraFeed is Ownable {
    struct Post {
        uint256 id;
        uint256 profileId;
        string contentHash; // IPFS hash of encrypted content
        uint256 timestamp;
        uint256 stakeAmount;
        uint256 upvotes;
        uint256 downvotes;
        bool moderated;
        bool removed;
    }
    
    DecentraProfile public profileContract;
    AttentionToken public tokenContract;
    
    Post[] public posts;
    mapping(uint256 => uint256[]) private _profilePosts;
    mapping(uint256 => mapping(address => bool)) public votes; // Track user votes per post
    
    event PostCreated(uint256 indexed postId, uint256 indexed profileId, string contentHash);
    event PostModerated(uint256 indexed postId, bool removed);
    event ReputationUpdated(uint256 indexed profileId, int256 delta);
    
    constructor(address _profileAddress, address _tokenAddress) {
        profileContract = DecentraProfile(_profileAddress);
        tokenContract = AttentionToken(_tokenAddress);
    }
    
    function createPost(string memory contentHash, uint256 stakeAmount) external {
        uint256 profileId = profileContract.addressToTokenId(msg.sender);
        require(profileId != 0, "No profile exists");
        
        // Stake tokens for post promotion
        tokenContract.burnFrom(msg.sender, stakeAmount);
        
        uint256 postId = posts.length;
        posts.push(Post({
            id: postId,
            profileId: profileId,
            contentHash: contentHash,
            timestamp: block.timestamp,
            stakeAmount: stakeAmount,
            upvotes: 0,
            downvotes: 0,
            moderated: false,
            removed: false
        }));
        
        _profilePosts[profileId].push(postId);
        emit PostCreated(postId, profileId, contentHash);
    }
    
    function vote(uint256 postId, bool isUpvote) external {
        require(postId < posts.length, "Invalid post");
        require(!posts[postId].removed, "Post removed");
        require(!votes[postId][msg.sender], "Already voted");
        
        uint256 voterProfileId = profileContract.addressToTokenId(msg.sender);
        require(voterProfileId != 0, "No profile exists");
        
        if (isUpvote) {
            posts[postId].upvotes++;
            // Reward creator with tokens proportional to voter reputation
            uint256 reward = profileContract.reputation(voterProfileId) * 10**18;
            tokenContract.mint(profileContract.ownerOf(posts[postId].profileId), reward);
        } else {
            posts[postId].downvotes++;
        }
        
        votes[postId][msg.sender] = true;
        
        // Update creator reputation
        int256 reputationDelta = isUpvote ? int256(1) : int256(-1);
        profileContract.updateReputation(posts[postId].profileId, reputationDelta);
        emit ReputationUpdated(posts[postId].profileId, reputationDelta);
    }
    
    // Called by AI moderation service
    function moderatePost(uint256 postId, bool shouldRemove) external onlyOwner {
        require(postId < posts.length, "Invalid post");
        posts[postId].moderated = true;
        posts[postId].removed = shouldRemove;
        emit PostModerated(postId, shouldRemove);
        
        if (shouldRemove) {
            // Penalize creator for violating content policy
            profileContract.updateReputation(posts[postId].profileId, -10);
        }
    }
    
    // Zero-knowledge proof verification for private content access
    function verifyPrivateAccess(
        uint256 postId,
        uint256[2] memory a,
        uint256[2][2] memory b,
        uint256[2] memory c,
        uint256[1] memory input
    ) external view returns (bool) {
        // In production, this would call a zk-SNARK verifier contract
        // For demo purposes, we'll simulate successful verification
        return true;
    }
    
    function getProfilePosts(uint256 profileId) external view returns (uint256[] memory) {
        return _profilePosts[profileId];
    }
}