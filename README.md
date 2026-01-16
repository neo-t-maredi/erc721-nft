# ERC-721 NFT

A basic ERC-721 (NFT) implementation built from scratch using Foundry. Learning project for understanding the NFT standard.

## What I Built

- Full ERC-721 implementation (no OpenZeppelin)
- Mint, transfer, approve, burn
- tokenURI for metadata support
- Foundry test suite
- Deployment script for local/testnet

## Tech Stack

- Solidity 0.8.19
- Foundry (Forge, Cast, Anvil)

## Usage

### Build
```bash
forge build
```

### Test
```bash
forge test
```

### Deploy (Local)
```bash
# Terminal 1
anvil

# Terminal 2
forge script script/Deploy.s.sol:DeployScript --rpc-url http://127.0.0.1:8545 --private-key <ANVIL_PRIVATE_KEY> --broadcast
```

### Interact
```bash
# Mint an NFT
cast send <CONTRACT_ADDRESS> "mint(address)" <WALLET_ADDRESS> --rpc-url http://localhost:8545 --private-key <PRIVATE_KEY>

# Check owner of token
cast call <CONTRACT_ADDRESS> "ownerOf(uint256)" 0 --rpc-url http://localhost:8545

# Set metadata base URI
cast send <CONTRACT_ADDRESS> "setBaseURI(string)" "https://mysite.com/nft/" --rpc-url http://localhost:8545 --private-key <PRIVATE_KEY>

# Get token metadata URI
cast call <CONTRACT_ADDRESS> "tokenURI(uint256)" 0 --rpc-url http://localhost:8545
```

## Key Differences from ERC-20

| ERC-20 | ERC-721 |
|--------|---------|
| Fungible (all tokens identical) | Non-fungible (each token unique) |
| `balanceOf` returns amount | `balanceOf` returns count |
| No token IDs | Each token has unique `tokenId` |
| Decimals (18) | No decimals (1 NFT = 1 NFT) |
| No metadata | `tokenURI` for images/attributes |

## Lessons Learned

- Each NFT has a unique tokenId starting from 0
- tokenURI connects on-chain token to off-chain metadata
- Approval works per-token or per-operator (setApprovalForAll)
- Same transfer patterns as ERC-20 but with tokenId instead of amount