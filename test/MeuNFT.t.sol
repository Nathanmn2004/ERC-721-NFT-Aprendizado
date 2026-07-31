// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MeuNFT} from "../src/MeuNFT.sol";

contract MeuNFTTest is Test {
    MeuNFT private nft;

    address private owner;
    address private alice;
    address private bob;

    function setUp() public {
        owner = makeAddr("owner");
        alice = makeAddr("alice");
        bob = makeAddr("bob");

        nft = new MeuNFT(owner);
    }

    function testContractInformation() public view {
        assertEq(nft.name(), "Meu NFT");
        assertEq(nft.symbol(), "MNFT");
        assertEq(nft.owner(), owner);
    }

    function testOwnerCanMintNFT() public {
        string memory uri = "ipfs://exemplo/0.json";

        vm.prank(owner);

        uint256 tokenId = nft.safeMint(alice, uri);

        assertEq(tokenId, 0);
        assertEq(nft.ownerOf(tokenId), alice);
        assertEq(nft.tokenURI(tokenId), uri);
        assertEq(nft.balanceOf(alice), 1);
    }

    function testNonOwnerCannotMint() public {
        vm.prank(alice);
        vm.expectRevert();

        nft.safeMint(alice, "ipfs://exemplo/0.json");
    }

    function testOwnerCanTransferNFT() public {
        vm.prank(owner);
        uint256 tokenId = nft.safeMint(alice, "ipfs://exemplo/0.json");

        vm.prank(alice);
        nft.safeTransferFrom(alice, bob, tokenId);

        assertEq(nft.ownerOf(tokenId), bob);
        assertEq(nft.balanceOf(alice), 0);
        assertEq(nft.balanceOf(bob), 1);
    }

    function testTokenIdsIncrease() public {
        vm.startPrank(owner);

        uint256 firstId = nft.safeMint(alice, "ipfs://exemplo/0.json");
        uint256 secondId = nft.safeMint(bob, "ipfs://exemplo/1.json");

        vm.stopPrank();

        assertEq(firstId, 0);
        assertEq(secondId, 1);
        assertEq(nft.nextTokenId(), 2);
    }
}