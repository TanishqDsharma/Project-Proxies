// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/CounterV1.sol";
import "forge-std/Test.sol";

contract Boundaries is Test {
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

    function testAuthority() public {
        CounterV2 next = new CounterV2();
        vm.expectRevert();
        proxy.upgradeToAndCall(address(next), "");
        vm.expectRevert();
        proxy.increment();
        vm.prank(actor);
        proxy.upgradeToAndCall(address(next), "");
        vm.expectRevert();
        CounterV2(address(proxy)).add(4);
        vm.expectRevert();
        logic.initialize(actor);
    }
}
