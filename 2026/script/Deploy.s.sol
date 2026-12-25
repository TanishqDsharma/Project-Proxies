// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/CounterV1.sol";
import "forge-std/Script.sol";

contract Deploy is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        bytes memory init = abi.encodeCall(Counter.initialize, (actor));
        Counter logic = new Counter();
        Counter transparent = Counter(address(new TransparentUpgradeableProxy(address(logic), actor, init)));
        UpgradeableBeacon beacon = new UpgradeableBeacon(address(logic), actor);
        Counter shared = Counter(address(new BeaconProxy(address(beacon), init)));
        CounterV1 proxy = CounterV1(address(new ERC1967Proxy(address(new CounterV1()), init)));
        vm.stopBroadcast();
    }
}

contract LocalDemo is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        bytes memory init = abi.encodeCall(Counter.initialize, (actor));
        Counter logic = new Counter();
        Counter transparent = Counter(address(new TransparentUpgradeableProxy(address(logic), actor, init)));
        UpgradeableBeacon beacon = new UpgradeableBeacon(address(logic), actor);
        Counter shared = Counter(address(new BeaconProxy(address(beacon), init)));
        CounterV1 proxy = CounterV1(address(new ERC1967Proxy(address(new CounterV1()), init)));
        transparent.increment();
        shared.increment();
        proxy.increment();
        proxy.upgradeToAndCall(address(new CounterV2()), "");
        CounterV2(address(proxy)).add(2);
        vm.stopBroadcast();
    }
}
