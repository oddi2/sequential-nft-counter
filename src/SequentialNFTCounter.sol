// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Sequential NFT Counter
/// @notice Minimal self-contained NFT-like counter that mints sequential IDs.
/// @dev This contract is intentionally framework-free. It does not implement ERC-721 transfers.
interface ISequentialNFTCounter {
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    function mint() external returns (uint256 tokenId);
    function totalMinted() external view returns (uint256);
    function balanceOf(address owner) external view returns (uint256);
    function ownerOf(uint256 tokenId) external view returns (address);
    function maxPerAddress() external view returns (uint256);
}

/// @notice Helpers for sequential token IDs.
library TokenIdLib {
    /// @notice Returns the next ID after `total`.
    function nextId(uint256 total) internal pure returns (uint256) {
        return total + 1;
    }

    /// @notice Checks whether `tokenId` is within the minted range.
    function isMinted(uint256 tokenId, uint256 total) internal pure returns (bool) {
        return tokenId > 0 && tokenId <= total;
    }
}

/// @title SequentialNFTCounter
/// @notice Mints token IDs in order with a supply cap and per-address cap.
contract SequentialNFTCounter is ISequentialNFTCounter {
    using TokenIdLib for uint256;

    /// @notice Human-readable collection name.
    string public constant name = "Sequential NFT Counter";
    /// @notice Short collection symbol.
    string public constant symbol = "SEQNFT";
    /// @notice Maximum number of tokens that can ever be minted.
    uint256 public immutable maxSupply;
    /// @notice Maximum number of tokens one address can hold.
    uint256 public immutable maxPerAddress;
    /// @notice Address allowed to move the admin role.
    address public admin;
    /// @notice Total number of tokens minted so far.
    uint256 private _totalMinted;
    /// @notice Owner lookup for each token ID.
    mapping(uint256 => address) private _owners;
    /// @notice Mint count per address.
    mapping(address => uint256) private _balances;

    error NotAdmin(address caller);
    error ZeroAddress();
    error ZeroQuantity();
    error InvalidMaxSupply();
    error InvalidAddressCap();
    error SupplyExhausted(uint256 supply);
    error AddressCapReached(address minter, uint256 cap);
    error NonexistentToken(uint256 tokenId);

    event AdminTransferred(address indexed previousAdmin, address indexed newAdmin);
    event Minted(address indexed minter, uint256 indexed tokenId, uint256 newTotal);

    modifier onlyAdmin() {
        if (msg.sender != admin) revert NotAdmin(msg.sender);
        _;
    }

    /// @notice Deploys the counter.
    /// @param supplyCap Maximum number of tokens.
    /// @param addressCap Maximum tokens per address.
    constructor(uint256 supplyCap, uint256 addressCap) {
        if (supplyCap == 0) revert InvalidMaxSupply();
        if (addressCap == 0) revert InvalidAddressCap();
        admin = msg.sender;
        maxSupply = supplyCap;
        maxPerAddress = addressCap;
        emit AdminTransferred(address(0), msg.sender);
    }

    /// @notice Mints the next token to the caller.
    /// @return tokenId The newly minted token ID.
    function mint() external returns (uint256 tokenId) {
        tokenId = _mintTo(msg.sender);
    }

    /// @notice Mints several sequential tokens to the caller.
    /// @param quantity Number of tokens to mint.
    /// @return tokenIds The newly minted token IDs.
    function mintBatch(uint256 quantity) external returns (uint256[] memory tokenIds) {
        if (quantity == 0) revert ZeroQuantity();
        tokenIds = new uint256[](quantity);
        for (uint256 i = 0; i < quantity; i++) {
            tokenIds[i] = _mintTo(msg.sender);
        }
    }

    /// @notice Returns the total number of minted tokens.
    function totalMinted() external view returns (uint256) {
        return _totalMinted;
    }

    /// @notice Returns how many tokens `owner` currently holds.
    function balanceOf(address owner) external view returns (uint256) {
        if (owner == address(0)) revert ZeroAddress();
        return _balances[owner];
    }

    /// @notice Returns the owner of `tokenId`.
    function ownerOf(uint256 tokenId) external view returns (address owner) {
        owner = _owners[tokenId];
        if (owner == address(0)) revert NonexistentToken(tokenId);
    }

    /// @notice Returns true when `tokenId` has been minted.
    function exists(uint256 tokenId) external view returns (bool) {
        return tokenId.isMinted(_totalMinted);
    }

    /// @notice Returns how many tokens can still be minted globally.
    function remainingSupply() external view returns (uint256) {
        return maxSupply - _totalMinted;
    }

    /// @notice Returns how many tokens `minter` can still mint.
    function remainingFor(address minter) external view returns (uint256) {
        if (minter == address(0)) revert ZeroAddress();
        uint256 used = _balances[minter];
        if (used >= maxPerAddress) return 0;
        return maxPerAddress - used;
    }

    /// @notice Returns all token IDs held by `owner`.
    /// @dev Scans the minted range. Intended for off-chain reads, not on-chain logic.
    function tokensOf(address owner) external view returns (uint256[] memory tokenIds) {
        if (owner == address(0)) revert ZeroAddress();
        uint256 count = 0;
        for (uint256 i = 1; i <= _totalMinted; i++) {
            if (_owners[i] == owner) {
                count++;
            }
        }
        tokenIds = new uint256[](count);
        uint256 index = 0;
        for (uint256 tokenId = 1; tokenId <= _totalMinted; tokenId++) {
            if (_owners[tokenId] == owner) {
                tokenIds[index] = tokenId;
                index++;
            }
        }
    }

    /// @notice Moves the admin role to `newAdmin`.
    function transferAdmin(address newAdmin) external onlyAdmin {
        if (newAdmin == address(0)) revert ZeroAddress();
        emit AdminTransferred(admin, newAdmin);
        admin = newAdmin;
    }

    /// @notice ERC-165-style interface support for this learning interface.
    function supportsInterface(bytes4 interfaceId) external pure returns (bool) {
        return interfaceId == 0x01ffc9a7 || interfaceId == type(ISequentialNFTCounter).interfaceId;
    }

    /// @dev Shared mint path used by mint and mintBatch.
    function _mintTo(address minter) private returns (uint256 tokenId) {
        if (_totalMinted >= maxSupply) revert SupplyExhausted(maxSupply);
        if (_balances[minter] >= maxPerAddress) revert AddressCapReached(minter, maxPerAddress);
        tokenId = _totalMinted.nextId();
        _totalMinted = tokenId;
        _owners[tokenId] = minter;
        _balances[minter] += 1;
        emit Transfer(address(0), minter, tokenId);
        emit Minted(minter, tokenId, tokenId);
    }
}
