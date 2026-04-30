# Foundry NFT Collection

This project contains two ERC-721 NFT examples built with Foundry:

- `TribeNft`: a fixed six-piece NFT collection using IPFS metadata.
- `MoodNft`: a fully on-chain dynamic NFT whose image and metadata change when the owner flips its mood.

The project is intended for learning, local testing, and testnet deployment.

## Contract Addresses

### Sepolia

| Contract | Address |
| --- | --- |
| `TribeNft` | `0xf3882e8343bf1f2f28d7d45cf734db202fa19cfe` |
| `MoodNft` | `0xf8b1326a6c7d0cfebc8030e188315564ebb1bb40` |

## Contracts

### TribeNft

`src/TribeNft.sol`

`TribeNft` is a simple ERC-721 collection using `ERC721URIStorage`.

Key behavior:

- Name: `Tribe`
- Symbol: `TRB`
- Max supply: `6`
- Token metadata is stored as IPFS URIs.
- `mintNft(string tokenUri)` mints one NFT using the URI passed in.
- The mint interaction script mints all six configured Tribe metadata URIs.

The six Tribe metadata files live in:

```text
metadata/
```

The local Tribe image assets live in:

```text
img/tribe/
```

The deployed contract uses IPFS URIs from `script/DeployTribeNft.s.sol`; local image paths do not affect already pinned metadata.

### MoodNft

`src/MoodNft.sol`

`MoodNft` is a dynamic, fully on-chain NFT. It stores SVG image URIs in the contract and returns Base64-encoded JSON from `tokenURI()`.

Key behavior:

- Name: `Mood NFT`
- Symbol: `MOOD`
- Public minting is enabled.
- New tokens start as `Happy`.
- Owners, approved users, and operators can change mood.
- `flipMood(uint256 tokenId)` cycles through six moods:

```text
Happy -> Sad -> Angry -> Confused -> Blessed -> Legendary -> Happy
```

The Mood SVG files live in:

```text
img/mood/
```

`script/DeployMoodNft.s.sol` reads those SVG files, converts each one to a `data:image/svg+xml;base64,...` URI, and passes them into the constructor.

## Scripts

### Deployment

```text
script/DeployTribeNft.s.sol
script/DeployMoodNft.s.sol
```

### Interactions

```text
script/Interactions.s.sol
```

Available interaction scripts:

- `MintTribeNft`: mints all six Tribe NFTs.
- `MintMoodNft`: mints one Mood NFT.
- `FlipMoodNft`: flips Mood NFT token ID `0`.

## Setup

Install dependencies:

```bash
make install
```

Build:

```bash
forge build
```

Run all tests:

```bash
forge test
```

Run only Mood NFT tests:

```bash
make testMood
```

Format:

```bash
forge fmt
```

## Environment

Create a `.env` file with the values needed for the networks you use.

Common Sepolia variables:

```bash
SEPOLIA_RPC_URL=...
SEPOLIA_PRIVATE_KEY=...
ETHERSCAN_API_KEY=...
SEPOLIA_CHAIN_ID=11155111
```

Never commit `.env` or private keys.

## Local Development

Start Anvil:

```bash
make anvil
```

Deploy Tribe locally:

```bash
make deploy
```

Mint Tribe locally:

```bash
make mint
```

Deploy Mood locally:

```bash
make deployMood
```

Mint Mood locally:

```bash
make mintMoodNft
```

Flip Mood locally:

```bash
make flipMoodNft
```

## Sepolia Deployment

### TribeNft

Deploy:

```bash
make deploy ARGS="--network sepolia"
```

Mint all six Tribe NFTs:

```bash
make mint ARGS="--network sepolia"
```

### MoodNft

Deploy:

```bash
make deployMood ARGS="--network sepolia"
```

Mint one Mood NFT:

```bash
make mintMoodNft ARGS="--network sepolia"
```

Flip token ID `0`:

```bash
make flipMoodNft ARGS="--network sepolia"
```

## Checking Mood State

Call `getMood(tokenId)`:

```bash
cast call <MOOD_NFT_CONTRACT_ADDRESS> "getMood(uint256)(uint8)" 0 --rpc-url $SEPOLIA_RPC_URL
```

Mood values:

```text
0 = Happy
1 = Sad
2 = Angry
3 = Confused
4 = Blessed
5 = Legendary
```

## Importing NFTs Into MetaMask

After deployment and minting:

1. Open MetaMask.
2. Switch to the same network, such as Sepolia.
3. Go to the NFTs tab.
4. Click Import NFT.
5. Paste the deployed contract address.
6. Enter the token ID.

For Tribe, token IDs minted by the all-mint script are:

```text
0, 1, 2, 3, 4, 5
```

For Mood, the first minted token is:

```text
0
```

MetaMask may cache NFT metadata. If a Mood NFT image does not update immediately after flipping, wait and refresh.

## Metadata Notes

### TribeNft

Tribe metadata is off-chain JSON pinned to IPFS. The contract stores token URIs such as:

```text
ipfs://.../tribe_ape_0001_black_gold_standalone.json
```

For reliable testnet viewing, keep metadata and images pinned with an IPFS pinning service such as Pinata, or keep your own IPFS node online.

### MoodNft

Mood metadata is generated fully on-chain. `tokenURI()` returns:

```text
data:application/json;base64,...
```

The JSON includes an image field that also uses a Base64 data URI:

```text
data:image/svg+xml;base64,...
```

This means Mood NFT does not require IPFS for metadata or images.

## Deployment Gas Note

`MoodNft` stores six SVG image URIs on-chain, so deployment is heavier than `TribeNft`. The richer the SVG files are, the higher the deployment gas cost becomes.

Minting and flipping are much cheaper than deployment because the images are already stored in the contract.
