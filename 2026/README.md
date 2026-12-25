# CounterV1

Compare UUPS authorization, transparent proxy administration and a shared beacon. State lives at a fixed namespace. Each proxy is initialized atomically and the implementation is locked.

**Unaudited educational build. Use a disposable Anvil chain only.**

## Run locally

Use Bash with Git, Make and Foundry. The CI target is Foundry 1.11.0 and solc 0.8.39. Run these commands from the directory containing this README.

```sh
make deps
make check
make demo
forge test --gas-report
forge coverage
```

Run `anvil` in a second terminal on its default port. Use `make local` to send the demonstration transactions from its first unlocked account. The demo creates a fresh deployment on each run. Never point it at a public endpoint.

## Architecture

```mermaid
flowchart LR
  User --> CounterV1
  CounterV1 --> Accounting["Proxy namespace"]
  Accounting --> Result["Counter state"]
```

Increment once before a UUPS upgrade. Adding two via V2 yields three. Transparent and beacon instances retain independent counts.

## Verification

The workflow test executes the scripted scenario and checks resulting balances or state transitions. The fuzz suite runs 1,000 cases. The invariant suite checks the following property after randomized calls.

```solidity
address(beacon.implementation())==address(logic)
```

See [the walkthrough](docs/GUIDE.md) for call order and the generated interface reference. [Review trust assumptions](SECURITY.md) before adapting any contract.
