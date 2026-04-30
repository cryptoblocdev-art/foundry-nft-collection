-include .env

.PHONY: all test clean deploy fund help install snapshot format anvil zktest

DEFAULT_ANVIL_KEY := 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
DEFAULT_ZKSYNC_LOCAL_KEY := 0x7726827caac94a7f9e1b160f7ea819f172f7b6f9d2a97f992c38edeab82d4110
LOCAL_RPC_URL ?= http://localhost:8545
LOCAL_PRIVATE_KEY ?= $(DEFAULT_ANVIL_KEY)
ETHEREUM_CHAIN_ID ?= 1
SEPOLIA_CHAIN_ID ?= 11155111
MONAD_TESTNET_RPC_URL ?= https://testnet-rpc.monad.xyz/
MONAD_TESTNET_CHAIN_ID ?= 10143
NETWORK := $(word 2,$(filter --network %,$(ARGS)))

all: clean remove install update build

# Clean the repo
clean  :; forge clean

# Remove modules
remove :; rm -rf .gitmodules && rm -rf .git/modules/* && rm -rf lib && touch .gitmodules && git add . && git commit -m "modules"

install :; forge install cyfrin/foundry-devops@0.2.2 && forge install foundry-rs/forge-std@v1.8.2 && forge install openzeppelin/openzeppelin-contracts@v5.0.2

# Update Dependencies
update:; forge update

build:; forge build

test :; forge test 

testMood :; forge test --match-path test/MoodNftTest.t.sol

zktest :; foundryup-zksync && forge test --zksync && foundryup

snapshot :; forge snapshot

format :; forge fmt

anvil :; anvil -m 'test test test test test test test test test test test junk' --steps-tracing --block-time 1

NETWORK_ARGS := --rpc-url $(LOCAL_RPC_URL) --private-key $(LOCAL_PRIVATE_KEY) --broadcast

ifeq ($(NETWORK),ethereum)
	NETWORK_ARGS := --rpc-url $(ETHEREUM_RPC_URL) --private-key $(ETHEREUM_PRIVATE_KEY) --chain $(ETHEREUM_CHAIN_ID) --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) -vvvv
endif

ifeq ($(NETWORK),sepolia)
	NETWORK_ARGS := --rpc-url $(SEPOLIA_RPC_URL) --private-key $(SEPOLIA_PRIVATE_KEY) --chain $(SEPOLIA_CHAIN_ID) --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) -vvvv
endif

ifeq ($(NETWORK),monad)
	NETWORK_ARGS := --rpc-url $(MONAD_RPC_URL) --private-key $(MONAD_PRIVATE_KEY) --chain $(MONAD_CHAIN_ID) --broadcast -vvvv
endif

ifeq ($(NETWORK),monad-testnet)
	NETWORK_ARGS := --rpc-url $(MONAD_TESTNET_RPC_URL) --private-key $(MONAD_TESTNET_PRIVATE_KEY) --chain $(MONAD_TESTNET_CHAIN_ID) --broadcast -vvvv
endif

deploy:
	@forge script script/DeployTribeNft.s.sol:DeployTribeNft $(NETWORK_ARGS)

mint:
	@forge script script/Interactions.s.sol:MintTribeNft ${NETWORK_ARGS}

deployMood:
	@forge script script/DeployMoodNft.s.sol:DeployMoodNft $(NETWORK_ARGS)

mintMoodNft:
	@forge script script/Interactions.s.sol:MintMoodNft $(NETWORK_ARGS)

flipMoodNft:
	@forge script script/Interactions.s.sol:FlipMoodNft $(NETWORK_ARGS)

zkdeploy: 
	@forge create src/OurToken.sol:OurToken --rpc-url http://127.0.0.1:8011 --private-key $(DEFAULT_ZKSYNC_LOCAL_KEY) --legacy --zksync
