// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract KumzzyToken is ERC20, Ownable {
    error KumzzyToken__CantMintToZeroAddress();
    error KumzzyToken__NeedMoreThanZero();

    constructor() ERC20("KumzzyToken", "Kum") Ownable(msg.sender) {}

    function mint(address to, uint256 amount) external onlyOwner {
        if (to == address(0)) {
            revert KumzzyToken__CantMintToZeroAddress();
        }
        if (amount == 0) {
            revert KumzzyToken__NeedMoreThanZero();
        }
        _mint(to, amount);
    }
}
