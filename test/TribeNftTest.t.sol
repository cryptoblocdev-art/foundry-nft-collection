// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {TribeNft} from "../src/TribeNft.sol";
import {DeployTribeNft} from "../script/DeployTribeNft.s.sol";

contract TribeNftTest is Test {
    DeployTribeNft deployer;
    TribeNft public tribeNft;

    address public constant USER = address(1);
    string[6] public tokenUris;

    function setUp() public {
        deployer = new DeployTribeNft();
        tribeNft = deployer.run();
        tokenUris = deployer.getTokenUris();
    }

    function testNameIsCorrect() public view {
        assertEq(tribeNft.name(), "Tribe");
    }

    function testSymbolIsCorrect() public view {
        assertEq(tribeNft.symbol(), "TRB");
    }

    function testMaxSupplyIsSix() public view {
        assertEq(tribeNft.MAX_SUPPLY(), 6);
    }

    function testMintNft() public {
        vm.prank(USER);
        tribeNft.mintNft(tokenUris[0]);

        assertEq(tribeNft.balanceOf(USER), 1);
    }

    function testMintedNftHasOwnerAndTokenUri() public {
        vm.prank(USER);
        tribeNft.mintNft(tokenUris[0]);

        assertEq(tribeNft.ownerOf(0), USER);
        assertEq(tribeNft.tokenURI(0), tokenUris[0]);
    }

    function testTokenCounterIncrementsAfterMint() public {
        vm.prank(USER);
        tribeNft.mintNft(tokenUris[0]);

        assertEq(tribeNft.getTokenCounter(), 1);
    }

    function testMultipleMintsUseSequentialTokenIds() public {
        vm.startPrank(USER);
        tribeNft.mintNft(tokenUris[0]);
        tribeNft.mintNft(tokenUris[1]);
        vm.stopPrank();

        assertEq(tribeNft.ownerOf(0), USER);
        assertEq(tribeNft.ownerOf(1), USER);
        assertEq(tribeNft.tokenURI(0), tokenUris[0]);
        assertEq(tribeNft.tokenURI(1), tokenUris[1]);
        assertEq(tribeNft.balanceOf(USER), 2);
        assertEq(tribeNft.getTokenCounter(), 2);
    }

    function testCannotMintMoreThanMaxSupply() public {
        vm.startPrank(USER);

        for (uint256 i = 0; i < tokenUris.length; i++) {
            tribeNft.mintNft(tokenUris[i]);
        }

        vm.expectRevert(TribeNft.TribeNft__MaxSupplyReached.selector);
        tribeNft.mintNft(tokenUris[0]);

        vm.stopPrank();
    }
}
