// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {TokenFactory} from "../src/TokenFactory.sol";
import {PulseToken} from "../src/PulseToken.sol";

contract TokenFactoryTest is Test {
    // QMS Pulse arayüzünün izin verdiği üst sınır (tam token)
    uint256 internal constant MAX_SUPPLY = 1e15;

    event TokenCreated(address indexed creator, address indexed token, string name, string symbol, uint256 supply);

    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    TokenFactory internal factory;

    function setUp() public {
        factory = new TokenFactory();
    }

    function _create(address creator, string memory name, string memory symbol, uint256 supply)
        internal
        returns (PulseToken)
    {
        vm.prank(creator);
        return PulseToken(factory.createToken(name, symbol, supply));
    }

    // Küçük bir adres havuzu, fuzz'da aynı adresin tekrar gelmesini sık sık sağlar
    function _addr(uint8 seed) internal pure returns (address) {
        return address(uint160(0x1000 + (seed % 4)));
    }

    function test_MintsWholeSupplyToCreator() public {
        PulseToken token = _create(alice, "My Token", "MYT", 1_000_000);

        assertEq(token.name(), "My Token");
        assertEq(token.symbol(), "MYT");
        assertEq(token.decimals(), 18);
        assertEq(token.totalSupply(), 1_000_000 ether);
        assertEq(token.balanceOf(alice), 1_000_000 ether);
        assertEq(token.balanceOf(address(factory)), 0);
    }

    function test_EmitsTokenCreated() public {
        address expected = vm.computeCreateAddress(address(factory), vm.getNonce(address(factory)));

        vm.expectEmit(true, true, false, true, address(factory));
        emit TokenCreated(alice, expected, "My Token", "MYT", 1_000_000);

        PulseToken token = _create(alice, "My Token", "MYT", 1_000_000);
        assertEq(address(token), expected);
    }

    function test_CountsSameCreatorOnce() public {
        _create(alice, "A", "A", 1);
        _create(alice, "B", "B", 2);

        assertEq(factory.totalTokens(), 2);
        assertEq(factory.uniqueCreators(), 1);
        assertEq(factory.tokensCreatedBy(alice), 2);

        _create(bob, "C", "C", 3);

        assertEq(factory.totalTokens(), 3);
        assertEq(factory.uniqueCreators(), 2);
        assertEq(factory.tokensCreatedBy(bob), 1);
    }

    function test_EachCallCreatesNewToken() public {
        PulseToken first = _create(alice, "A", "A", 1);
        PulseToken second = _create(alice, "A", "A", 1);

        assertTrue(address(first) != address(second));
    }

    function test_FactoryCannotReceiveEther() public {
        (bool ok,) = address(factory).call{value: 1 ether}("");
        assertFalse(ok);
    }

    // Taşma olursa tüm çağrı geri alınır, sayaçlar artmaz
    function test_SupplyOverflowRevertsWithoutCounting() public {
        vm.prank(alice);
        vm.expectRevert();
        factory.createToken("Big", "BIG", type(uint256).max);

        assertEq(factory.totalTokens(), 0);
        assertEq(factory.uniqueCreators(), 0);
    }

    function testFuzz_SupplyGoesToCreator(address creator, uint256 supply) public {
        vm.assume(creator != address(0));
        supply = bound(supply, 1, MAX_SUPPLY);

        PulseToken token = _create(creator, "Fuzz", "FZZ", supply);

        assertEq(token.totalSupply(), supply * 1e18);
        assertEq(token.balanceOf(creator), supply * 1e18);
        assertEq(factory.totalTokens(), 1);
        assertEq(factory.uniqueCreators(), 1);
    }

    function testFuzz_UniqueCreatorsMatchesDistinctAddresses(uint8 a, uint8 b, uint8 c) public {
        address[3] memory creators = [_addr(a), _addr(b), _addr(c)];
        for (uint256 i; i < creators.length; i++) {
            _create(creators[i], "T", "T", 1);
        }

        uint256 distinct = 1;
        if (creators[1] != creators[0]) distinct++;
        if (creators[2] != creators[0] && creators[2] != creators[1]) distinct++;

        assertEq(factory.totalTokens(), 3);
        assertEq(factory.uniqueCreators(), distinct);
    }
}
