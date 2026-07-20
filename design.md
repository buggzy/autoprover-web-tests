# SimpleVault
ERC4626-like single-asset vault.
- totalAssets() == token.balanceOf(vault).
- deposit pulls assets; shares = assets if totalSupply==0 else assets*totalSupply/totalAssets; shares>0.
- withdraw burns shares rounded up in vault's favor; caller is owner or approved; sends exact assets.
- receiver/assets zero revert. No admin freeze of withdrawals.
- Donations must not enable theft beyond ordinary dilution; first depositor gets shares==assets.
