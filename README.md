# sequential-nft-counter

A small learning project for minting NFTs with sequential token IDs. It keeps the contract self-contained so it can be compiled with plain `solc` and read without a framework.

## What it does
- Mints token IDs in order: 1, 2, 3, ...
- Enforces a maximum supply set at deployment.
- Enforces a per-address mint cap.
- Keeps `totalMinted()`, `balanceOf`, and `ownerOf` views.
- Emits `Transfer` and `Minted` events for each new token.
- Supports `mintBatch(uint256)` for multiple mints in one transaction.

## Edge cases to know
- The first token ID is `1`, not `0`.
- `ownerOf` reverts for unknown token IDs.
- `mint` reverts when supply or address cap is reached.
- `mintBatch` mints until the cap is hit; if the batch would cross a cap, the whole call reverts.
- Only the admin can move the admin role.
- There is no transfer function in this learning version; tokens stay with the minter.

## Compile
    ./scripts/compile.sh

The script calls `solc --bin --abi` and writes artifacts to `build/`.

## Deploy sketch
Deploy with a supply cap and an address cap:

    SequentialNFTCounter(10000, 5)

Then call `mint()` from a wallet. Check `totalMinted()` after each transaction.

## Tests and checks
There is no test framework in this repo. Run the compiler script and a standalone syntax check:

    solc --bin --abi src/SequentialNFTCounter.sol

## Limitations
- No metadata URI, royalties, or transfer logic.
- `tokensOf` scans the full minted range, so it is a view helper only.
- The contract is intentionally small and framework-free.
