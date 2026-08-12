# Gas notes

This project uses plain `solc`; there is no framework gas snapshot.

## Mint path
- `mint()` writes one owner slot, one balance slot, and one total counter slot.
- The `Transfer` and `Minted` events are emitted once each.
- Sequential IDs avoid a separate random-number or search step.

## Batch path
- `mintBatch(n)` reuses the same internal mint path in a loop.
- Cost grows linearly with `n`.
- The call reverts entirely if any mint would cross the supply or address cap.

## View helpers
- `tokensOf` scans from 1 to `totalMinted`; it is for off-chain calls.
- `remainingSupply` and `remainingFor` are constant-time reads.

## Practical notes
- Keep batches small on mainnet; large batches can exceed block gas limits.
- The contract stores no metadata URI, so deployment gas stays lower.
- Test gas numbers on a local node before production use.
