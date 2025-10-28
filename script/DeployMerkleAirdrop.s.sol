// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {KumzzyToken} from "src/KumzzyToken.sol";
import {MerkleAirdrop} from "src/MerkleAirdrop.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DeployMerkleAirdrop is Script {
    KumzzyToken public token;
    MerkleAirdrop public airdropToken;
    bytes32 public merkleRoot = 0xc9e04b899c61774c5d4aa7eb7bac455f8ed52dc54e2a8110284a514f6a46e1d4;

    uint256 public constant AIRDROP_AMOUNT = 10 * 1e18 * 6; // total airdrop amount for 6 users

    function deployAirdropToken() public returns (KumzzyToken, MerkleAirdrop) {
        vm.startBroadcast();
        token = new KumzzyToken();
        airdropToken = new MerkleAirdrop(merkleRoot, IERC20(address(token)));
        token.mint(token.owner(), AIRDROP_AMOUNT);
        token.transfer(address(airdropToken), AIRDROP_AMOUNT);
        vm.stopBroadcast();
        return (token, airdropToken);
    }

    function run() external returns (KumzzyToken, MerkleAirdrop) {
        return deployAirdropToken();
    }
}
