# Local walkthrough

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

## Interface notes

@notice Compare UUPS authorization, transparent proxy administration and a shared beacon. State lives at a fixed namespace. Each proxy is initialized atomically and the implementation is locked.
contract Counter {

- function _state() internal pure returns (State storage s) {
@notice Assign the sole operator once in proxy storage.

- function initialize(address owner) external {
@notice Read the proxy's running count.

- function count() external view returns (uint256) {
@notice Increase by one. Only the configured operator may update state.

- function increment() external {
@notice UUPS variant. Transparent and beacon instances use the plain Counter.
contract CounterV1 is Counter, UUPSUpgradeable {

- function _authorizeUpgrade(address) internal view override {
@notice Second implementation preserving the original namespace.
contract CounterV2 is CounterV1 {
@notice Increase the count by a custom amount.

- function add(uint256 n) external {

## Reproduce measurements

Run forge snapshot to refresh .gas-snapshot. Compare numbers only with the same compiler, optimizer and test inputs. Use forge test -vvvv for per-call event and balance traces.
