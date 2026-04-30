// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721URIStorage, ERC721} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {Base64} from "@openzeppelin/contracts/utils/Base64.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";

contract MoodNft is ERC721URIStorage {
    using Strings for uint256;

    error MoodNft__NotOwnerOrApproved();

    uint256 private s_tokenCounter;

    string private s_happySvgImageUri;
    string private s_sadSvgImageUri;
    string private s_angrySvgImageUri;
    string private s_confusedSvgImageUri;
    string private s_blessedSvgImageUri;
    string private s_legendarySvgImageUri;

    enum Mood {
        Happy,
        Sad,
        Angry,
        Confused,
        Blessed,
        Legendary
    }

    mapping(uint256 tokenId => Mood mood) private s_tokenIdToMood;

    event MoodChanged(uint256 indexed tokenId, Mood newMood);

    constructor(
        string memory happySvgImageUri,
        string memory sadSvgImageUri,
        string memory angrySvgImageUri,
        string memory confusedSvgImageUri,
        string memory blessedSvgImageUri,
        string memory legendarySvgImageUri
    ) ERC721("Mood NFT", "MOOD") {
        s_happySvgImageUri = happySvgImageUri;
        s_sadSvgImageUri = sadSvgImageUri;
        s_angrySvgImageUri = angrySvgImageUri;
        s_confusedSvgImageUri = confusedSvgImageUri;
        s_blessedSvgImageUri = blessedSvgImageUri;
        s_legendarySvgImageUri = legendarySvgImageUri;
    }

    function mintNft() external {
        uint256 tokenId = s_tokenCounter;

        s_tokenIdToMood[tokenId] = Mood.Happy;

        _safeMint(msg.sender, tokenId);

        s_tokenCounter++;
    }

    function flipMood(uint256 tokenId) external {
        _checkCanChangeMood(tokenId);

        uint256 currentMood = uint256(s_tokenIdToMood[tokenId]);
        uint256 nextMood = (currentMood + 1) % 6;

        s_tokenIdToMood[tokenId] = Mood(nextMood);

        emit MoodChanged(tokenId, Mood(nextMood));
    }

    function setMood(uint256 tokenId, Mood newMood) external {
        _checkCanChangeMood(tokenId);

        s_tokenIdToMood[tokenId] = newMood;

        emit MoodChanged(tokenId, newMood);
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        ownerOf(tokenId);

        string memory imageUri = _getImageUri(tokenId);
        string memory mood = _getMoodString(tokenId);

        bytes memory metadata = abi.encodePacked(
            '{"name":"',
            name(),
            " #",
            tokenId.toString(),
            '", "description":"A fully on-chain mood-changing dynamic NFT.", ',
            '"attributes":[{"trait_type":"Mood","value":"',
            mood,
            '"}], "image":"',
            imageUri,
            '"}'
        );

        return string(abi.encodePacked("data:application/json;base64,", Base64.encode(metadata)));
    }

    function _checkCanChangeMood(uint256 tokenId) internal view {
        address owner = ownerOf(tokenId);

        bool isOwner = msg.sender == owner;
        bool isApproved = getApproved(tokenId) == msg.sender;
        bool isOperator = isApprovedForAll(owner, msg.sender);

        if (!isOwner && !isApproved && !isOperator) {
            revert MoodNft__NotOwnerOrApproved();
        }
    }

    function _getImageUri(uint256 tokenId) internal view returns (string memory) {
        Mood mood = s_tokenIdToMood[tokenId];

        if (mood == Mood.Happy) {
            return s_happySvgImageUri;
        }

        if (mood == Mood.Sad) {
            return s_sadSvgImageUri;
        }

        if (mood == Mood.Angry) {
            return s_angrySvgImageUri;
        }

        if (mood == Mood.Confused) {
            return s_confusedSvgImageUri;
        }

        if (mood == Mood.Blessed) {
            return s_blessedSvgImageUri;
        }

        return s_legendarySvgImageUri;
    }

    function _getMoodString(uint256 tokenId) internal view returns (string memory) {
        Mood mood = s_tokenIdToMood[tokenId];

        if (mood == Mood.Happy) {
            return "Happy";
        }

        if (mood == Mood.Sad) {
            return "Sad";
        }

        if (mood == Mood.Angry) {
            return "Angry";
        }

        if (mood == Mood.Confused) {
            return "Confused";
        }

        if (mood == Mood.Blessed) {
            return "Blessed";
        }

        return "Legendary";
    }

    function getMood(uint256 tokenId) external view returns (Mood) {
        ownerOf(tokenId);
        return s_tokenIdToMood[tokenId];
    }

    function getTokenCounter() external view returns (uint256) {
        return s_tokenCounter;
    }
}
