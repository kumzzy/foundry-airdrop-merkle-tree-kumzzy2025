// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {MerkleAirdrop} from "src/MerkleAirdrop.sol";
import {KumzzyToken} from "src/KumzzyToken.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ZkSyncChainChecker} from "lib/foundry-devops/src/ZkSyncChainChecker.sol";
import {DeployMerkleAirdrop} from "script/DeployMerkleAirdrop.s.sol";

contract MerkleAirdropTest is Test, ZkSyncChainChecker {
    bytes32 merkleRoot = 0xc9e04b899c61774c5d4aa7eb7bac455f8ed52dc54e2a8110284a514f6a46e1d4;

    bytes32 merkleProofOne = 0x20e85a461bf8120b35698bbb128d7813930bf37da5d43d94b84023f7c22c7dd9;
    bytes32 merkleProofTwo = 0x60447d18287022e84cf86c39c75dd24dc1fd2d4a36398fb120ae4bc0f5c9038a;
    bytes32 merkleProofThree = 0x1ea6bf0dccbc3f2d6e985cca69fe327a5560d049cbd254adc364526c2e06cf2f;
    bytes32[] s_merkleProof = [merkleProofOne, merkleProofTwo, merkleProofThree];

    uint256 public constant AIRDROP_AMOUNT = 10 * 1e18;
    KumzzyToken public token;
    MerkleAirdrop public airdropToken;

    address public user;
    address userTwo = makeAddr("userTwo");
    uint256 public userPrivKey;

    function setUp() public {
        if (!ZkSyncChainChecker.isZkSyncChain()) {
            // deploy this script
            DeployMerkleAirdrop deployer = new DeployMerkleAirdrop();
            (token, airdropToken) = deployer.deployAirdropToken();
        } else {
            token = new KumzzyToken();
            airdropToken = new MerkleAirdrop(merkleRoot, IERC20(address(token)));
        }

        (user, userPrivKey) = makeAddrAndKey("user");
        console.log("User address:", user);
        address owner = token.owner();

        vm.startPrank(owner);
        token.mint(owner, AIRDROP_AMOUNT * 6); // minting 6 tokens for airdrop
        token.transfer(address(airdropToken), AIRDROP_AMOUNT * 6);
        vm.stopPrank();
    }

    function testClaimAirdrop() public {
        uint256 userBalanceBefore = token.balanceOf(user);
        console.log("User balance before claim:", userBalanceBefore);

        // get message
        bytes32 digest = airdropToken.getMessageHash(user, AIRDROP_AMOUNT);

        // sign the message
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(userPrivKey, digest);

        vm.startPrank(userTwo);
        airdropToken.claimAirdrop(user, AIRDROP_AMOUNT, s_merkleProof, v, r, s);
        uint256 userBalanceAfter = token.balanceOf(user);
        console.log("User balance after claim:", userBalanceAfter);

        assertEq(userBalanceAfter - userBalanceBefore, AIRDROP_AMOUNT, "Airdrop amount not received correctly");
        vm.stopPrank();
    }

    function testCantClaimZeroAirdrop() public {
        // fet message
        bytes32 digest = airdropToken.getMessageHash(user, AIRDROP_AMOUNT);

        // sign message
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(userPrivKey, digest);

        vm.startPrank(userTwo);
        vm.expectRevert(MerkleAirdrop.MerkleAirdrop__InvalidSignature.selector);
        airdropToken.claimAirdrop(user, 0, s_merkleProof, v, r, s);
        vm.stopPrank();
    }

    function testUserCantClaimAirdropIfTheyHaveClaimedBefore() public {
        bytes32 digest = airdropToken.getMessageHash(user, AIRDROP_AMOUNT);

        //  sign the message
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(userPrivKey, digest);

        vm.startPrank(userTwo);
        airdropToken.claimAirdrop(user, AIRDROP_AMOUNT, s_merkleProof, v, r, s);
        vm.expectRevert(MerkleAirdrop.MerkleAirdrop__AccountHasClaimed.selector);
        airdropToken.claimAirdrop(user, AIRDROP_AMOUNT, s_merkleProof, v, r, s);
        vm.stopPrank();
    }
}
