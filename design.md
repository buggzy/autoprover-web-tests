# AccountingToken
Minimal accounting token.
1. Deployer is immutable owner; nothing may change it.
2. Only owner may mint; mint increases balance and totalSupply by amount.
3. Holder may burn only own tokens; burn decreases balance and totalSupply by amount.
4. transfer moves exactly amount; no change to totalSupply/allowances/third parties.
5. Self-transfer leaves balance unchanged.
6. approve sets allowance exactly; approve(address(0)) reverts.
7. transferFrom requires & consumes allowance exactly; no infinite allowance.
8. mint/transfer/approve to address(0) revert; insufficient balance reverts.
9. Ordinary holders can transfer their tokens when funded.
10. Always totalSupply == sum of balances.
