// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

import {ERC721URIStorage, ERC721} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";

contract TribeNft is ERC721URIStorage {
    error TribeNft__MaxSupplyReached();

    uint256 public constant MAX_SUPPLY = 6;
    uint256 private sTokenCounter;

    constructor() ERC721("Tribe", "TRB") {
        sTokenCounter = 0;
    }

    function mintNft(string memory tokenUri) public {
        if (sTokenCounter >= MAX_SUPPLY) {
            revert TribeNft__MaxSupplyReached();
        }

        _safeMint(msg.sender, sTokenCounter);
        _setTokenURI(sTokenCounter, tokenUri);
        sTokenCounter++;
    }

    function getTokenCounter() public view returns (uint256) {
        return sTokenCounter;
    }
}
