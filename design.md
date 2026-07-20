# TradeEscrow
Buyer deposits ETH; seller deposits ERC20; settle swaps both; timeout refund if incomplete.
- settle only when both deposited; once; ETH to seller; tokens to buyer.
- refund only after timeout and only if not both deposited; returns own deposit only.
