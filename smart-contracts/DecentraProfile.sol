// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract DecentraProfile is ERC721, Ownable {
    struct Profile {
        string handle;
        uint256 reputation;
        bool verified;
    }
    
    mapping(uint256 => Profile) public profiles;
    mapping(address => uint256) public addressToTokenId;
    mapping(string => bool) private _handleExists;
    
    uint256 private _tokenIdCounter;
    address public socialContract;
    
    modifier onlySocialContract() {
        require(msg.sender == socialContract, "Caller is not social contract");
        _;
    }
    
    constructor() ERC721("DecentraProfile", "DPROF") {}
    
    function setSocialContract(address _socialContract) external onlyOwner {
        socialContract = _socialContract;
    }
    
    function mintProfile(address to, string memory handle) external onlySocialContract returns (uint256) {
        require(!_handleExists[handle], "Handle already exists");
        
        _tokenIdCounter++;
        uint256 tokenId = _tokenIdCounter;
        _safeMint(to, tokenId);
        
        profiles[tokenId] = Profile({
            handle: handle,
            reputation: 100, // Starting reputation
            verified: false
        });
        
        addressToTokenId[to] = tokenId;
        _handleExists[handle] = true;
        
        return tokenId;
    }
    
    function updateReputation(uint256 tokenId, int256 delta) external onlySocialContract {
        if (delta > 0) {
            profiles[tokenId].reputation += uint256(delta);
        } else {
            uint256 absDelta = uint256(-delta);
            if (profiles[tokenId].reputation > absDelta) {
                profiles[tokenId].reputation -= absDelta;
            } else {
                profiles[tokenId].reputation = 0;
            }
        }
    }
    
    function verifyProfile(uint256 tokenId) external onlyOwner {
        profiles[tokenId].verified = true;
    }
}