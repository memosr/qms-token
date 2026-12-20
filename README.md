# MEMO Token on QMS Testnet

Simple ERC-20 token deployed on QMS Testnet 2 with Foundry + OpenZeppelin.

| | |
|---|---|
| Network | QMS Testnet (Chain ID 19480) |
| Contract | `0x9f88821DaEDcbF92445D20Ab5e789faD7B8c75f7` |
| Explorer | https://testnet.qmsscan.io/address/0x9f88821DaEDcbF92445D20Ab5e789faD7B8c75f7 |

## Deploy

```bash
forge build
forge create src/MemoToken.sol:MemoToken \
  --rpc-url https://rpc.testnet.qms.finance \
  --account <your-keystore> --broadcast
```
