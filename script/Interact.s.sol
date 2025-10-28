// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {MerkleAirdrop} from "src/MerkleAirdrop.sol";
import {KumzzyToken} from "src/KumzzyToken.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";

contract ClaimAirdropToken is Script {
    error ClaimAirdropToken__invalidSignatureLength();

    address CLAIMING_ACCOUNT = 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
    uint256 CLAIMING_AMOUNT = 10000000000000000000;
    bytes32 proofOne = 0x321bb405de947d04c335aad0fdaec09c0d760f7fc215017d55a6254c6445a0d4;
    bytes32 proofTwo = 0x68c0e496aaae021fb636e6f9a2224fcbbc7ffc3fe031d2f17a25be6db0db95f0;
    bytes32 proofThree = 0x1ea6bf0dccbc3f2d6e985cca69fe327a5560d049cbd254adc364526c2e06cf2f;

    bytes32[] merkleProof = [proofOne, proofTwo, proofThree];
    bytes private SIGNATURE =
        hex"0911e42432f430803ddcea319764f8bc66e0c1e458bbb1339e3e6a133be8df662e41789d83b20d8ecd1a932850061e3d92181f4d3ff97dcd83b7bdcfb59786571b";

    function claimAirdropToken(address airdrop) public {
        vm.startBroadcast();
        (uint8 v, bytes32 r, bytes32 s) = splitSignature(SIGNATURE);
        MerkleAirdrop(airdrop).claimAirdrop(CLAIMING_ACCOUNT, CLAIMING_AMOUNT, merkleProof, v, r, s);
        vm.stopBroadcast();
    }

    function splitSignature(bytes memory sig) public pure returns (uint8 v, bytes32 r, bytes32 s) {
        if (sig.length != 65) {
            revert ClaimAirdropToken__invalidSignatureLength();
        }
        assembly {
            r := mload(add(sig, 32))
            s := mload(add(sig, 64))
            v := byte(0, mload(add(sig, 96)))
        }
    }

    function run() external {
        address mostRecentDeployed = DevOpsTools.get_most_recent_deployment("MerkleAirdrop", block.chainid);
        claimAirdropToken(mostRecentDeployed);
    }
}
