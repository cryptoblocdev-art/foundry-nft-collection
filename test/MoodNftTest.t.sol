// SPDX-License-Identifier: MIT

pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";
import {MintMoodNft, FlipMoodNft} from "../script/Interactions.s.sol";
import {MoodNft} from "../src/MoodNft.sol";

contract MoodNftTest is Test {
    MoodNft private moodNft;
    MintMoodNft private mintMoodNft;
    FlipMoodNft private flipMoodNft;

    address private constant USER = address(1);
    address private constant OTHER_USER = address(2);

    string private constant HAPPY_SVG_URI = "data:image/svg+xml;base64,happy";
    string private constant SAD_SVG_URI = "data:image/svg+xml;base64,sad";
    string private constant ANGRY_SVG_URI = "data:image/svg+xml;base64,angry";
    string private constant CONFUSED_SVG_URI = "data:image/svg+xml;base64,confused";
    string private constant BLESSED_SVG_URI = "data:image/svg+xml;base64,blessed";
    string private constant LEGENDARY_SVG_URI = "data:image/svg+xml;base64,legendary";

    function setUp() public {
        moodNft = new MoodNft(
            HAPPY_SVG_URI, SAD_SVG_URI, ANGRY_SVG_URI, CONFUSED_SVG_URI, BLESSED_SVG_URI, LEGENDARY_SVG_URI
        );
        mintMoodNft = new MintMoodNft();
        flipMoodNft = new FlipMoodNft();
    }

    function testMintNftDefaultsToHappyMood() public {
        vm.prank(USER);
        moodNft.mintNft();

        assertEq(moodNft.ownerOf(0), USER);
        assertEq(uint256(moodNft.getMood(0)), uint256(MoodNft.Mood.Happy));
        assertEq(moodNft.getTokenCounter(), 1);
    }

    function testAnyoneCanMint() public {
        vm.prank(USER);
        moodNft.mintNft();

        vm.prank(OTHER_USER);
        moodNft.mintNft();

        assertEq(moodNft.ownerOf(0), USER);
        assertEq(moodNft.ownerOf(1), OTHER_USER);
        assertEq(moodNft.getTokenCounter(), 2);
    }

    function testMintMoodScriptMintsNft() public {
        mintMoodNft.mintNftOnContract(address(moodNft));

        address owner = moodNft.ownerOf(0);

        assertEq(moodNft.balanceOf(owner), 1);
        assertEq(uint256(moodNft.getMood(0)), uint256(MoodNft.Mood.Happy));
        assertEq(moodNft.getTokenCounter(), 1);
    }

    function testOwnerCanFlipMood() public {
        vm.startPrank(USER);
        moodNft.mintNft();
        moodNft.flipMood(0);
        vm.stopPrank();

        assertEq(uint256(moodNft.getMood(0)), uint256(MoodNft.Mood.Sad));
    }

    function testOwnerCanSetMood() public {
        vm.startPrank(USER);
        moodNft.mintNft();
        moodNft.setMood(0, MoodNft.Mood.Legendary);
        vm.stopPrank();

        assertEq(uint256(moodNft.getMood(0)), uint256(MoodNft.Mood.Legendary));
    }

    function testFlipMoodScriptFlipsMintedToken() public {
        mintMoodNft.mintNftOnContract(address(moodNft));
        flipMoodNft.flipMoodOnContract(address(moodNft), 0);

        assertEq(uint256(moodNft.getMood(0)), uint256(MoodNft.Mood.Sad));
    }

    function testApprovedUserCanFlipMood() public {
        vm.prank(USER);
        moodNft.mintNft();

        vm.prank(USER);
        moodNft.approve(OTHER_USER, 0);

        vm.prank(OTHER_USER);
        moodNft.flipMood(0);

        assertEq(uint256(moodNft.getMood(0)), uint256(MoodNft.Mood.Sad));
    }

    function testOperatorCanFlipMood() public {
        vm.prank(USER);
        moodNft.mintNft();

        vm.prank(USER);
        moodNft.setApprovalForAll(OTHER_USER, true);

        vm.prank(OTHER_USER);
        moodNft.flipMood(0);

        assertEq(uint256(moodNft.getMood(0)), uint256(MoodNft.Mood.Sad));
    }

    function testFlipMoodCyclesBackToHappy() public {
        vm.startPrank(USER);
        moodNft.mintNft();

        for (uint256 i = 0; i < 6; i++) {
            moodNft.flipMood(0);
        }

        vm.stopPrank();

        assertEq(uint256(moodNft.getMood(0)), uint256(MoodNft.Mood.Happy));
    }

    function testNonOwnerCannotChangeMood() public {
        vm.prank(USER);
        moodNft.mintNft();

        vm.prank(OTHER_USER);
        vm.expectRevert(MoodNft.MoodNft__NotOwnerOrApproved.selector);
        moodNft.flipMood(0);
    }

    function testTokenUriUsesHappyMetadataAfterMint() public {
        vm.prank(USER);
        moodNft.mintNft();

        assertEq(moodNft.tokenURI(0), _expectedTokenUri(0, "Happy", HAPPY_SVG_URI));
    }

    function testTokenUriUsesUpdatedMetadataAfterFlip() public {
        vm.startPrank(USER);
        moodNft.mintNft();
        moodNft.flipMood(0);
        vm.stopPrank();

        assertEq(moodNft.tokenURI(0), _expectedTokenUri(0, "Sad", SAD_SVG_URI));
    }

    function _expectedTokenUri(uint256 tokenId, string memory mood, string memory imageUri)
        private
        view
        returns (string memory)
    {
        bytes memory metadata = abi.encodePacked(
            '{"name":"',
            moodNft.name(),
            " #",
            vm.toString(tokenId),
            '", "description":"A fully on-chain mood-changing dynamic NFT.", ',
            '"attributes":[{"trait_type":"Mood","value":"',
            mood,
            '"}], "image":"',
            imageUri,
            '"}'
        );

        return string(abi.encodePacked("data:application/json;base64,", Base64.encode(metadata)));
    }
}
