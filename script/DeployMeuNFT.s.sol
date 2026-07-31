// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {MeuNFT} from "../src/MeuNFT.sol";

contract DeployMeuNFT is Script {
    function run() external returns (MeuNFT nft) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        nft = new MeuNFT(deployer);

        vm.stopBroadcast();
    }
}