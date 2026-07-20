# TinyLend
Collateral/debt with oracle price 1e18.
- healthy iff collateral*price/1e18*0.75e18/1e18 >= debt.
- borrow/withdraw revert if unhealthy afterwards.
- liquidate only unhealthy; seizes debt/price*(1+5%) capped by user collateral.
- totalDebt == sum debts; healthy not liquidatable.
