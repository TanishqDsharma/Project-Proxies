// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/CounterV1.sol";
import "forge-std/Test.sol";

contract Suite is Test {
    address actor = address(0xA11CE);
    bytes init;
    Counter logic;
    Counter transparent;
    UpgradeableBeacon beacon;
    Counter shared;
    CounterV1 proxy;

    function setUp() public {
        vm.startPrank(actor);
        init = abi.encodeCall(Counter.initialize, (actor));
        logic = new Counter();
        transparent = Counter(address(new TransparentUpgradeableProxy(address(logic), actor, init)));
        beacon = new UpgradeableBeacon(address(logic), actor);
        shared = Counter(address(new BeaconProxy(address(beacon), init)));
        proxy = CounterV1(address(new ERC1967Proxy(address(new CounterV1()), init)));
        vm.stopPrank();
    }

    function testWorkflow() public {
        vm.startPrank(actor);
        transparent.increment();
        shared.increment();
        proxy.increment();
        proxy.upgradeToAndCall(address(new CounterV2()), "");
        CounterV2(address(proxy)).add(2);
        assertEq(proxy.count(), 3);
        assertEq(shared.count(), 1);
        assertEq(transparent.count(), 1);
        vm.expectRevert();
        proxy.initialize(actor);
        vm.stopPrank();
    }

    function testFuzzUpgrade(uint96 n) public {
        vm.startPrank(actor);
        proxy.increment();
        proxy.upgradeToAndCall(address(new CounterV2()), "");
        CounterV2(address(proxy)).add(n);
        assertEq(proxy.count(), uint256(n) + 1);
    }

    function invariantAccounting() public view {
        assertTrue(address(beacon.implementation()) == address(logic));
    }
}
