# Reusable Foundry network config.
# Copy this into a Makefile, then set deploy targets for your project scripts.

DEFAULT_ANVIL_KEY := 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

LOCAL_RPC_URL ?= http://localhost:8545
LOCAL_PRIVATE_KEY ?= $(DEFAULT_ANVIL_KEY)
ETHEREUM_CHAIN_ID ?= 1
SEPOLIA_CHAIN_ID ?= 11155111
MONAD_TESTNET_RPC_URL ?= https://testnet-rpc.monad.xyz/
MONAD_TESTNET_CHAIN_ID ?= 10143

NETWORK := $(word 2,$(filter --network %,$(ARGS)))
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
