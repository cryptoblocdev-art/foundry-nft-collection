// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {TribeNft} from "../src/TribeNft.sol";

contract DeployTribeNft is Script {
    string public constant TRIBE_APE_0001_URI =
        "ipfs://QmTgs6Vmey7f2qExWvpYHHsc1gSy5niTvkAsnVjBUM2KWv/tribe_ape_0001_black_gold_standalone.json";
    string public constant TRIBE_APE_0002_URI =
        "ipfs://QmTgs6Vmey7f2qExWvpYHHsc1gSy5niTvkAsnVjBUM2KWv/tribe_ape_0002_purple_cyber_standalone.json";
    string public constant TRIBE_APE_0003_URI =
        "ipfs://QmTgs6Vmey7f2qExWvpYHHsc1gSy5niTvkAsnVjBUM2KWv/tribe_ape_0003_orange_bubblegum_standalone.json";
    string public constant TRIBE_APE_0004_URI =
        "ipfs://QmTgs6Vmey7f2qExWvpYHHsc1gSy5niTvkAsnVjBUM2KWv/tribe_ape_0004_teal_king_standalone.json";
    string public constant TRIBE_APE_0005_URI =
        "ipfs://QmTgs6Vmey7f2qExWvpYHHsc1gSy5niTvkAsnVjBUM2KWv/tribe_ape_0005_golden_mythic_standalone.json";
    string public constant TRIBE_APE_0006_URI =
        "ipfs://QmTgs6Vmey7f2qExWvpYHHsc1gSy5niTvkAsnVjBUM2KWv/tribe_ape_0006_blue_cyber_standalone.json";

    function run() external returns (TribeNft) {
        vm.startBroadcast();
        TribeNft tribeNft = new TribeNft();
        vm.stopBroadcast();
        return tribeNft;
    }

    function getTokenUris() public pure returns (string[6] memory) {
        string[6] memory tokenUris;
        tokenUris[0] = TRIBE_APE_0001_URI;
        tokenUris[1] = TRIBE_APE_0002_URI;
        tokenUris[2] = TRIBE_APE_0003_URI;
        tokenUris[3] = TRIBE_APE_0004_URI;
        tokenUris[4] = TRIBE_APE_0005_URI;
        tokenUris[5] = TRIBE_APE_0006_URI;
        return tokenUris;
    }
}
