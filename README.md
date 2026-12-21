# QMS Token Contracts

ERC-20 contracts for QMS Testnet (chain ID 19480), built with Foundry and OpenZeppelin Contracts v5.

| Contract | What it is |
|---|---|
| `src/MemoToken.sol` | MEMO, a fixed 1,000,000 token ERC-20 already deployed on QMS Testnet. |
| `src/SimpleToken.sol` | The ERC-20 that [QMS Pulse](https://github.com/memosr/qms-pulse) deploys from its Deploy tab. Name, symbol and supply come from the user; the whole supply (18 decimals) is minted to the deployer and there is no later minting. |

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

## Build and test

```bash
git submodule update --init --recursive
forge fmt --check
forge build --sizes
forge test -vvv
```

`test/SimpleToken.t.sol` covers name, symbol and decimals, minting the full supply to the deployer, a fuzz test over the 1 to 10^15 supply range used by QMS Pulse, zero supply, and transfers. CI runs the same steps on every push.

## Deploy MemoToken manually

```bash
FOUNDRY_PROFILE=memo forge create src/MemoToken.sol:MemoToken \
  --rpc-url https://rpc.testnet.qms.finance \
  --account <your-keystore> --broadcast
```
