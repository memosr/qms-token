# QMS Token Contracts

ERC-20 contracts for QMS Testnet (chain ID 19480), built with Foundry and OpenZeppelin Contracts v5.

| Contract | What it is |
|---|---|
| `src/MemoToken.sol` | MEMO, a fixed 1,000,000 token ERC-20 already deployed on QMS Testnet. |
| `src/SimpleToken.sol` | The ERC-20 that [QMS Pulse](https://github.com/memosr/qms-pulse) deployed directly before the factory existed. Name, symbol and supply come from the user; the whole supply (18 decimals) is minted to the deployer and there is no later minting. |
| `src/TokenFactory.sol` | Creates a new `PulseToken` per call and counts usage on chain (`totalTokens`, `uniqueCreators`). QMS Pulse's Deploy tab uses it. |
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

## SimpleToken

`SimpleToken` mints the whole supply to `msg.sender`, so it cannot be used through a factory (the supply would go to the factory). QMS Pulse deployed it directly before `TokenFactory` existed; it is kept for reference. The contract accepts a supply of 0 and deploys a token with no balance.

## QMS Pulse integration

QMS Pulse only needs the factory address and ABI, kept in `src/lib/factory.ts` there. It calls `createToken`, reads the new token's address from the `TokenCreated` event, and reads `totalTokens` and `uniqueCreators` from the QMS RPC. QMS Pulse allows a supply of 1 to 10^15 whole tokens. If the factory is redeployed, update the address in `src/lib/factory.ts`.

## TokenFactory

| | |
|---|---|
| Network | QMS Testnet (chain ID 19480) |
| Contract | `0xc0285A3396Fe14EEdf4342b202101eA399864F83` |
| Deployed in block | 195048 |
| Explorer | https://testnet.qmsscan.io/address/0xc0285A3396Fe14EEdf4342b202101eA399864F83 |

Built with the default profile (solc 0.8.33, optimizer on, 200 runs).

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
