// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract AttentionToken is ERC20, Ownable {
    address public socialContract;
    
    modifier onlySocialContract() {
        require(msg.sender == socialContract, "Caller is not social contract");
        _;
    }
    
    constructor() ERC20("AttentionToken", "ATTN") {
        _mint(msg.sender, 1000000 * 10**decimals());
    }
    
    function setSocialContract(address _socialContract) external onlyOwner {
        socialContract = _socialContract;
    }
    
    function mint(address to, uint256 amount) external onlySocialContract {
        _mint(to, amount);
    }
    
    function burnFrom(address account, uint256 amount) external onlySocialContract {
        _burn(account, amount);
    }
}