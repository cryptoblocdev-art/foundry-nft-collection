// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";
import {MoodNft} from "../src/MoodNft.sol";

contract DeployMoodNft is Script {
    string private constant HAPPY_SVG_PATH = "img/mood/happy.svg";
    string private constant SAD_SVG_PATH = "img/mood/sad.svg";
    string private constant ANGRY_SVG_PATH = "img/mood/angry.svg";
    string private constant CONFUSED_SVG_PATH = "img/mood/confused.svg";
    string private constant BLESSED_SVG_PATH = "img/mood/blessed.svg";
    string private constant LEGENDARY_SVG_PATH = "img/mood/legendary.svg";

    function run() external returns (MoodNft) {
        string memory happySvgImageUri = svgToImageUri(vm.readFile(HAPPY_SVG_PATH));
        string memory sadSvgImageUri = svgToImageUri(vm.readFile(SAD_SVG_PATH));
        string memory angrySvgImageUri = svgToImageUri(vm.readFile(ANGRY_SVG_PATH));
        string memory confusedSvgImageUri = svgToImageUri(vm.readFile(CONFUSED_SVG_PATH));
        string memory blessedSvgImageUri = svgToImageUri(vm.readFile(BLESSED_SVG_PATH));
        string memory legendarySvgImageUri = svgToImageUri(vm.readFile(LEGENDARY_SVG_PATH));

        vm.startBroadcast();
        MoodNft moodNft = new MoodNft(
            happySvgImageUri,
            sadSvgImageUri,
            angrySvgImageUri,
            confusedSvgImageUri,
            blessedSvgImageUri,
            legendarySvgImageUri
        );
        vm.stopBroadcast();

        return moodNft;
    }

    function svgToImageUri(string memory svg) public pure returns (string memory) {
        return string.concat("data:image/svg+xml;base64,", Base64.encode(bytes(svg)));
    }
}
