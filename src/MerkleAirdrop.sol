// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {KumzzyToken} from "src/KumzzyToken.sol";
import {SafeERC20, IERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

contract MerkleAirdrop is EIP712 {
    using SafeERC20 for IERC20;

    error MerkleAirdrop__InvalidProof();
    error MerkleAirdrop__AccountHasClaimed();
    error MerkleAirdrop__InvalidSignature();

    event AirdropClaimed(address indexed account, uint256 amount);

    struct AirdropClaim {
        address account;
        uint256 amount;
    }

    bytes32 public constant MESSAGE_TYPEHASH = keccak256("AirdropClaim({address account, uint256 amount})");
    bytes32 private immutable i_merkleRoot;
    IERC20 private immutable i_airdropToken;

    mapping(address account => bool claimed) private s_hasClaimed;

    constructor(bytes32 merkleRoot, IERC20 airdropToken) EIP712("MerkleAirdrop", "1") {
        i_merkleRoot = merkleRoot;
        i_airdropToken = airdropToken;
    }

    // i want another user to claim the airdrop on behalf of an account while the account still recieves the airdrop
    function claimAirdrop(
        address account,
        uint256 amount,
        bytes32[] calldata merkleProof,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) public {
        if (s_hasClaimed[account]) {
            revert MerkleAirdrop__AccountHasClaimed();
        }

        if (!_isValidSignature(account, getMessageHash(account, amount), v, r, s)) {
            revert MerkleAirdrop__InvalidSignature();
        }

        bytes32 merkleLeaf = keccak256(bytes.concat(keccak256(abi.encode(account, amount))));

        if (!MerkleProof.verify(merkleProof, i_merkleRoot, merkleLeaf)) {
            revert MerkleAirdrop__InvalidProof();
        }

        // before transferring the tokens, i want to know if an account have claimed or not to avoid reentrancy attack
        s_hasClaimed[account] = true;

        emit AirdropClaimed(account, amount);
        i_airdropToken.safeTransfer(account, amount);
    }
    // get the message hash to be signed off-chain

    function getMessageHash(address account, uint256 amount) public view returns (bytes32) {
        return
            _hashTypedDataV4(keccak256(abi.encode(MESSAGE_TYPEHASH, AirdropClaim({account: account, amount: amount}))));
    }

    // internal function to verify the signature
    function _isValidSignature(address account, bytes32 digest, uint8 v, bytes32 r, bytes32 s)
        internal
        pure
        returns (bool)
    {
        (address signer,,) = ECDSA.tryRecover(digest, v, r, s);
        return signer == account;
    }

    // external function
    function getAirdropToken() external view returns (IERC20) {
        return i_airdropToken;
    }

    function getMerkleRoots() external view returns (bytes32) {
        return i_merkleRoot;
    }
}
