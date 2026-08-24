# Deployment checklist

1. Compile with `./scripts/compile.sh`.
2. Confirm the compiler version is `0.8.20` or newer.
3. Choose a supply cap and a per-address cap.
4. Deploy `SequentialNFTCounter(supplyCap, addressCap)`.
5. Record the deployed address and constructor arguments.
6. Call `totalMinted()` and expect `0`.
7. Mint one token and verify `ownerOf(1)` returns the minter.
8. Mint up to the address cap and confirm the next call reverts.
9. Transfer admin only after the new address is verified.
10. Keep `build/` out of source control.

## Pre-deploy checks
- [ ] Supply cap is greater than zero.
- [ ] Address cap is greater than zero.
- [ ] Admin address is controlled by the deployer.
- [ ] Compiler output has no warnings that affect bytecode.
- [ ] The team understands there is no token transfer function.

## Post-deploy checks
- [ ] `totalMinted()` returns zero.
- [ ] `maxSupply()` and `maxPerAddress()` match the intended values.
- [ ] First mint produces token ID `1`.
- [ ] Events show the expected minter and token ID.
- [ ] Address cap and supply cap revert paths were tested.
