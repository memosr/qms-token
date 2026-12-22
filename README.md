# QMS Token Contracts

ERC-20 contracts for QMS Testnet (chain ID 19480), built with Foundry and OpenZeppelin Contracts v5.

| Contract | What it is |
|---|---|
| `src/MemoToken.sol` | MEMO, a fixed 1,000,000 token ERC-20 already deployed on QMS Testnet. |
| `src/SimpleToken.sol` | The ERC-20 that [QMS Pulse](https://github.com/memosr/qms-pulse) deploys from its Deploy tab. Name, symbol and supply come from the user; the whole supply (18 decimals) is minted to the deployer and there is no later minting. |
| `src/TokenFactory.sol` | Creates a new `PulseToken` per call and counts usage on chain (`totalTokens`, `uniqueCreators`). |
| `src/PulseToken.sol` | The fixed-supply ERC-20 the factory creates. Same as `SimpleToken`, except the supply goes to a recipient passed in by the factory (the caller), not to `msg.sender`. |

## MemoToken

| | |
|---|---|
| Network | QMS Testnet (chain ID 19480) |
| Contract | `0x9f88821DaEDcbF92445D20Ab5e789faD7B8c75f7` |
| Explorer | https://testnet.qmsscan.io/address/0x9f88821DaEDcbF92445D20Ab5e789faD7B8c75f7 |

**Verification note:** MemoToken was compiled with solc 0.8.33 and the **optimizer disabled**, and it is verified on the explorer with those settings. The default profile now enables the optimizer, so use the `memo` profile to reproduce the verified bytecode:

```bash
FOUNDRY_PROFILE=memo forge build   # output in out-memo/
```

## SimpleToken and QMS Pulse

QMS Pulse ships the compiled ABI and bytecode of `SimpleToken` in `src/lib/simpleToken.json`. The default profile builds it with solc 0.8.33 and the optimizer on (200 runs).

After changing `SimpleToken.sol`, rebuild and copy the artifact into QMS Pulse (assuming both repos sit side by side):

```bash
forge build
python3 -c "import json; b = json.load(open('out/SimpleToken.sol/SimpleToken.json')); \
json.dump({'abi': b['abi'], 'bytecode': b['bytecode']['object']}, \
open('../qms-pulse/src/lib/simpleToken.json', 'w'), separators=(',', ':'))"
```

The contract accepts a supply of 0 and deploys a token with no balance. QMS Pulse only allows 1 to 10^15 whole tokens.

## TokenFactory

`createToken(name, symbol, supply)` deploys a `PulseToken` and mints `supply` whole tokens (18 decimals) to the caller. Each call emits:

```solidity
event TokenCreated(address indexed creator, address indexed token, string name, string symbol, uint256 supply);
```

`totalTokens` counts every token created, `uniqueCreators` counts distinct creator addresses, and `tokensCreatedBy(address)` gives the count per address. There is no owner, no fee and no upgrade path, and the factory has no payable function, so it never holds funds.

## Build and test

```bash
git submodule update --init --recursive
forge fmt --check
forge build --sizes
forge test -vvv
```

`test/TokenFactory.t.sol` covers the supply going to the creator (not the factory), the `TokenCreated` event, `uniqueCreators` counting a repeat creator once, rejected ETH, a supply overflow reverting without touching the counters, and fuzz tests over creators and supplies.

`test/SimpleToken.t.sol` covers name, symbol and decimals, minting the full supply to the deployer, a fuzz test over the 1 to 10^15 supply range used by QMS Pulse, zero supply, and transfers. CI runs the same steps on every push.

## Deploy MemoToken manually

```bash
FOUNDRY_PROFILE=memo forge create src/MemoToken.sol:MemoToken \
  --rpc-url https://rpc.testnet.qms.finance \
  --account <your-keystore> --broadcast
```
