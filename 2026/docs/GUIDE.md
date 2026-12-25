# Storage and upgrades

The test deploys three proxy addresses over two initial implementations. Initializers are encoded in proxy creation data so each instance owns its own storage. The implementation constructor writes a nonzero sentinel to lock direct initialization.

The UUPS operator calls upgradeToAndCall. The transparent owner manages the ProxyAdmin created by the proxy. The beacon owner changes the implementation shared by its followers. The custom hashed slot is specific to this example. Preserve its field order and validate new layouts separately.

## Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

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

~~~

## Contract reference

### `initialize`

Assign the sole operator once in proxy storage.

~~~solidity
function initialize(address owner) external
~~~

### `count`

Read the proxy's running count.

~~~solidity
function count() external view returns (uint256)
~~~

### `increment`

Increase by one. Only the configured operator may update state.

~~~solidity
function increment() external
~~~

### `add`

Increase the count by a custom amount.

~~~solidity
function add(uint256 n) external
~~~

## Reproduce verification

Use `forge test --match-contract Boundaries -vvvv` for edge cases and `forge test --match-contract Suite` for the complete workflow, fuzz cases and invariants. Run `forge coverage` and inspect the row for `src/CounterV1.sol`. The combined total also includes dependency code. A passing invariant only checks the property written in the test over the generated calls.

Local verification used Forge 1.3.5 and Solidity 0.8.30 with the Cancun EVM and 200 optimizer runs. The configuration targets Solidity 0.8.39. Regenerate gas measurements with `forge snapshot` when changing the compiler.

## Continuous integration configuration

The following workflow is provided for review. It is inactive until installed at `.github/workflows/portfolio.yml` in the repository root.

~~~yaml
name: Portfolio checks
on: [push, pull_request]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: false
      - uses: foundry-rs/foundry-toolchain@v1
        with:
          version: v1.11.0
      - run: |
          if [ -d 2026 ]; then cd 2026; fi
          make deps check demo
          forge test --gas-report
          forge coverage
~~~
