// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import { ERC721URIStorage, ERC721 } from "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";

import { Ownable } from "@openzeppelin/contracts/access/Ownable.sol";

contract MeuNFT is ERC721URIStorage, Ownable {
    uint256 private _nextTokenId;

    constructor(address initialOwner) ERC721("Meu NFT", "MNFT") Ownable(initialOwner) { }

    function safeMint(address recipient, string calldata metadataURI) external onlyOwner returns (uint256 tokenId) {
        tokenId = _nextTokenId;
        _nextTokenId++;

        _safeMint(recipient, tokenId);
        _setTokenURI(tokenId, metadataURI);
    }

    function nextTokenId() external view returns (uint256) {
        return _nextTokenId;
    }
}
