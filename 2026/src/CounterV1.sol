// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import "@openzeppelin/contracts/proxy/transparent/TransparentUpgradeableProxy.sol";
import "@openzeppelin/contracts/proxy/beacon/BeaconProxy.sol";
import "@openzeppelin/contracts/proxy/beacon/UpgradeableBeacon.sol";
/// @notice Compare UUPS authorization, transparent proxy administration and a shared beacon. State lives at a fixed namespace. Each proxy is initialized atomically and the implementation is locked.

contract Counter {
    struct State {
        address admin;
        uint256 count;
    }

    bytes32 private constant SLOT = keccak256("portfolio.counter.storage.v1");

    function _state() internal pure returns (State storage s) {
        bytes32 slot = SLOT;
        assembly {
            s.slot := slot
        }
    }

    constructor() {
        _state().admin = address(1);
    }
    /// @notice Assign the sole operator once in proxy storage.

    function initialize(address owner) external {
        require(owner != address(0) && _state().admin == address(0));
        _state().admin = owner;
    }
    /// @notice Read the proxy's running count.

    function count() external view returns (uint256) {
        return _state().count;
    }
    /// @notice Increase by one. Only the configured operator may update state.

    function increment() external {
        require(msg.sender == _state().admin);
        _state().count++;
    }
}
/// @notice UUPS variant. Transparent and beacon instances use the plain Counter.

contract CounterV1 is Counter, UUPSUpgradeable {
    function _authorizeUpgrade(address) internal view override {
        require(msg.sender == _state().admin);
    }
}
/// @notice Second implementation preserving the original namespace.

contract CounterV2 is CounterV1 {
    /// @notice Increase the count by a custom amount.
    function add(uint256 n) external {
        require(msg.sender == _state().admin);
        _state().count += n;
    }
}
