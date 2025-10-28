# Kumzzy Merkle Airdrop

This project implements a secure and efficient merkle tree-based airdrop system with signature verification. Users can claim their airdrop tokens by providing valid merkle proofs and signatures.

- [Kumzzy Merkle Airdrop](#foundry-airdrop-merkle-tree-kumzzy2025)
- [Getting Started](#getting-started)
  - [Requirements](#requirements)
  - [Quickstart](#quickstart)
- [Usage](#usage)
  - [Pre-deploy: Generate Merkle Proofs](#pre-deploy-generate-merkle-proofs)
- [Deploy](#deploy)
  - [Deploy to Anvil](#deploy-to-anvil)
  - [Deploy to Base Sepolia](#deploy-to-base-sepolia)
- [Interacting with Contracts](#interacting-with-contracts)
  - [Setup Anvil and Deploy Contracts](#setup-anvil-and-deploy-contracts)
  - [Sign Your Airdrop Claim](#sign-your-airdrop-claim)
  - [Claim Your Airdrop](#claim-your-airdrop)
  - [Check Claim Amount](#check-claim-amount)
- [Testing](#testing)
  - [Test Coverage](#test-coverage)
- [Estimate Gas](#estimate-gas)
- [Formatting](#formatting)
- [Thank You!](#thank-you)

# Getting Started

## Requirements

- [git](https://git-scm.com/book/en/v2/Getting-Started-Installing-Git)
  - You'll know you did it right if you can run `git --version` and you see a response like `git version x.x.x`
- [foundry](https://getfoundry.sh/)
  - You'll know you did it right if you can run `forge --version` and you see a response like `forge 0.2.0 (816e00b 2023-03-16T00:05:26.396218Z)`

## Quickstart

```bash
git clone https://github.com/kumzzy/foundry-airdrop-merkle-tree-kumzzy2025
cd foundry-airdrop-merkle-tree-kumzzy2025
make # or forge install && forge build if you don't have make 
```

# Usage

## Pre-deploy: Generate Merkle Proofs

We are going to generate merkle proofs for an array of addresses to airdrop funds to. If you'd like to work with the default addresses and proofs already created in this repo, skip to [deploy](#deploy).

If you'd like to work with a different array of addresses (the `whitelist` in `GenerateInput.s.sol`), you will need to follow these steps:

First, update the array of addresses to airdrop to in `GenerateInput.s.sol`. To generate the input file and then the merkle root and proofs, run:

Using make:

```bash
make deploy-generateInput
make deploy-MakeMerkle
```

Or using the commands directly:

```bash
forge script script/GenerateInput.s.sol:GenerateInput
forge script script/MakeMerkle.s.sol:MakeMerkleAirdrop
```

Then, retrieve the `root` from `script/target/output.json` and update `MERKLE_ROOT` in your `.env` file.

# Deploy

## Deploy to Anvil

```bash
# Run a local anvil node
make anvil
# Then, in a second terminal, deploy the token
make create-token
# Copy the KumzzyToken address and add it to your .env as TOKEN_ADDRESS

# Generate merkle tree (if you haven't already)
make deploy-generateInput
make deploy-MakeMerkle
# Copy the merkle root and add it to your .env as MERKLE_ROOT

# Deploy the airdrop contract
make create-airdrop
# Copy the MerkleAirdrop address and add it to your .env as AIRDROP_ADDRESS
```

## Deploy to Base Sepolia

Be sure you have the following:

- `BASE_SEPOLIA_RPC_URL` set in your `.env` file
- An account set up with cast wallet
  - Run `cast wallet import <ACCOUNT_NAME> --interactive` to set one up
  - [See here for more details](https://www.youtube.com/watch?v=VQe7cIpaE54)
- `ACCOUNT_NAME` set in your `.env` file matching your imported wallet name

```bash
# Deploy the token
make create-token
# You'll be prompted to enter your password
# Copy the KumzzyToken address and add it to your .env as TOKEN_ADDRESS

# Generate merkle tree (if you haven't already)
make deploy-generateInput
make deploy-MakeMerkle
# Copy the merkle root and add it to your .env as MERKLE_ROOT

# Deploy the airdrop contract
make create-airdrop
# Copy the MerkleAirdrop address and add it to your .env as AIRDROP_ADDRESS

# Fund the token contract and transfer to airdrop
make fund
make transfer
```

# Interacting with Contracts

The following steps allow you to claim airdrop tokens using signature verification and merkle proofs.

## Setup Anvil and Deploy Contracts

Run an anvil node and deploy contracts:

```bash
make anvil
# In another terminal
make create-token
make deploy-MakeMerkle
make create-airdrop
```

Copy the KumzzyToken and Airdrop contract addresses and paste them into the `TOKEN_ADDRESS` and `AIRDROP_ADDRESS` variables in your `.env` file.

## Sign Your Airdrop Claim  

First, get the message hash to sign:

```bash
make get-message
# Copy the output and add it to your .env as MESSAGE
```

Then sign the message:

```bash
make sign
# Copy the signature output
```

Retrieve the signature bytes outputted to the terminal and use the `split-signature` command to get v, r, s values:

```bash
make split-signature
# This will output V, R, and S values - add them to your .env
```

Additionally, if you have modified the claiming addresses in the merkle tree, you will need to update the proofs (which you can get from `script/target/output.json`).

## Claim Your Airdrop

Once you have your signature split into v, r, s components and your merkle proofs, run:

```bash
make claim
```

Or use the script version:

```bash
make claim-script
```

## Check Claim Amount

Then, check the claiming address balance has increased by running:

```bash
make balance
```

NOTE: The default claiming address will receive the airdropped tokens. Make sure this address is in your merkle tree whitelist.

## Testing

```bash
forge test
```

Or run with verbosity:

```bash
forge test -vvv
```

### Test Coverage

```bash
forge coverage
```

## Estimate Gas

You can estimate how much gas things cost by running:

```bash
forge snapshot
```

And you'll see an output file called `.gas-snapshot`

# Formatting

To run code formatting:

```bash
forge fmt
```

# Thank You

If you appreciated this, feel free to follow me or star this repo!

Connect with me on Twitter: [https://x.com/kumzzyy]

---

## Project Structure

```
.
├── script/
│   ├── DeployMerkleAirdrop.s.sol
│   ├── GenerateInput.s.sol
│   ├── MakeMerkle.s.sol
│   ├── Interact.s.sol
│   └── SplitSignature.s.sol
├── src/
│   ├── KumzzyToken.sol
│   └── MerkleAirdrop.sol
├── test/
├── Makefile
└── README.md
```

## Environment Variables

Create a `.env` file with the following variables:

```bash
# Network RPC URLs
BASE_SEPOLIA_RPC_URL=your_rpc_url_here

# Account Configuration
ACCOUNT_NAME=your_account_name
DEFAULT_ADDRESS=your_default_address
SENDER_ADDRESS=your_sender_address

# Contract Addresses (after deployment)
TOKEN_ADDRESS=deployed_token_address
AIRDROP_ADDRESS=deployed_airdrop_address

# Merkle Tree Configuration
MERKLE_ROOT=your_merkle_root
AIRDROP_AMOUNT=amount_in_wei

# Signature Components (after signing)
MESSAGE=message_hash
V=v_value
R=r_value
S=s_value

# Merkle Proofs (from output.json)
PROOF_HASH=your_proof_hash
```

## Features

- ✅ ERC20 Token (KumzzyToken) with minting capabilities
- ✅ Merkle tree-based whitelist verification
- ✅ Signature-based claim authorization
- ✅ Gas-efficient airdrop distribution
- ✅ Comprehensive test suite
- ✅ Easy deployment scripts

## Security Considerations

- Only whitelisted addresses can claim tokens
- Valid signature required for each claim
- Merkle proofs prevent unauthorized claims
- Each address can only claim once

## License

MIT

## Additional Resources

- [Cyfrin Updraft](https://updraft.cyfrin.io/)
- [Chainlink CCIP Documentation](https://docs.chain.link/ccip)
- [Foundry Documentation](https://book.getfoundry.sh/)

---

*This project is for educational purposes as part of the Cyfrin Foundry Solidity Course.*
# foundry-airdrop-merkle-tree-kumzzy2025
