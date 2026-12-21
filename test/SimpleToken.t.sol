// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {SimpleToken} from "../src/SimpleToken.sol";

contract SimpleTokenTest is Test {
    // QMS Pulse arayüzünün izin verdiği üst sınır (tam token)
    uint256 internal constant MAX_SUPPLY = 1e15;

    address internal deployer = makeAddr("deployer");
    address internal alice = makeAddr("alice");

    SimpleToken internal token;

    function setUp() public {
        vm.prank(deployer);
        token = new SimpleToken("My Token", "MYT", 1_000_000);
    }

    function test_Metadata() public view {
        assertEq(token.name(), "My Token");
        assertEq(token.symbol(), "MYT");
        assertEq(token.decimals(), 18);
    }

    function test_MintsWholeSupplyToDeployer() public view {
        assertEq(token.balanceOf(deployer), 1_000_000 ether);
        assertEq(token.totalSupply(), 1_000_000 ether);
    }

    function testFuzz_SupplyWithinUiRange(uint256 supply) public {
        supply = bound(supply, 1, MAX_SUPPLY);

        vm.prank(alice);
        SimpleToken t = new SimpleToken("Fuzz", "FZZ", supply);

        assertEq(t.totalSupply(), supply * 1e18);
        assertEq(t.balanceOf(alice), supply * 1e18);
    }

    // Arayüz 0'a izin vermiyor; kontrat ise 0 arzlı token'ı sorunsuz deploy eder
    function test_ZeroSupplyDeploysWithNoTokens() public {
        vm.prank(alice);
        SimpleToken t = new SimpleToken("Zero", "ZERO", 0);

        assertEq(t.totalSupply(), 0);
        assertEq(t.balanceOf(alice), 0);
    }

    function test_Transfer() public {
        vm.prank(deployer);
        assertTrue(token.transfer(alice, 250 ether));

        assertEq(token.balanceOf(alice), 250 ether);
        assertEq(token.balanceOf(deployer), 999_750 ether);
        assertEq(token.totalSupply(), 1_000_000 ether);
    }

    function test_TransferMoreThanBalanceReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        token.transfer(deployer, 1);
    }
}
