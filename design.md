# MiniSwap
Constant-product AMM tokenA/tokenB with feeBps=30.
- mint LP: first sqrt(a*b), else min proportional; burn pro-rata.
- swapExactAForB applies fee on input; out>=minBOut; updates reserves to balances.
- swaps alone must not decrease k measured with fee accounting.
- zero in/out and to=0 revert.
