//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract MyNFT {
    // Events
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    // Token name and symbol
    string public name;
    string public symbol;
    // Base URI for metadata
    string private _baseTokenUri;

    // Mapping from token ID to owner
    mapping(uint256 => address) private _owners;

    // Mapping from owner to token count
    mapping(address => uint256) private _balances;

    // Mapping from token ID to approved address
    mapping(uint256 => address) private _tokenApprovals;

    // Mapping from owner to operator approvals
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    // Token counter for minting
    uint256 private _tokenIdCounter;

    // Contract owner
    address public owner;

    constructor(string memory _name, string memory _symbol) {
        name = _name;
        symbol = _symbol;
        owner = msg.sender;
    }

    // How many NFTs does this address own?
    function balanceOf(address _owner) public view returns (uint256) {
        require(_owner != address(0), "ERC721: zero address");
        return _balances[_owner];
    }

    // Who owns this tokenId?
    function ownerOf(uint256 tokenId) public view returns (address) {
        address tokenOwner = _owners[tokenId];
        require(tokenOwner != address(0), "ERC721: token doesn't exist");
        return tokenOwner;
    }

    // Mint a new NFT
    function mint(address to) public returns (uint256) {
        require(msg.sender == owner, "ERC721: only owner can mint");
        require(to != address(0), "ERC721: mint to zero address");
        
        uint256 tokenId = _tokenIdCounter;
        _tokenIdCounter++;
        
        _balances[to]++;
        _owners[tokenId] = to;
        
        emit Transfer(address(0), to, tokenId);
        return tokenId;
    }

    // Approve someone to transfer a specific token
    function approve(address to, uint256 tokenId) public {
        address tokenOwner = ownerOf(tokenId);
        require(msg.sender == tokenOwner || isApprovedForAll(tokenOwner, msg.sender), 
            "ERC721: not authorized");
        require(to != tokenOwner, "ERC721: approval to owner");
        
        _tokenApprovals[tokenId] = to;
        emit Approval(tokenOwner, to, tokenId);
    }

    // Check who's approved for a token
    function getApproved(uint256 tokenId) public view returns (address) {
        require(_owners[tokenId] != address(0), "ERC721: token doesn't exist");
        return _tokenApprovals[tokenId];
    }

    // Approve/revoke operator for all your tokens
    function setApprovalForAll(address operator, bool approved) public {
        require(operator != msg.sender, "ERC721: approve to caller");
        _operatorApprovals[msg.sender][operator] = approved;
        emit ApprovalForAll(msg.sender, operator, approved);
    }

    // Check if operator is approved for all
    function isApprovedForAll(address tokenOwner, address operator) public view returns (bool) {
        return _operatorApprovals[tokenOwner][operator];
    }

    // Transfer token from one address to another
    function transferFrom(address from, address to, uint256 tokenId) public {
        require(_isApprovedOrOwner(msg.sender, tokenId), "ERC721: not authorized");
        require(to != address(0), "ERC721: transfer to zero address");
        
        // Clear approval
        _tokenApprovals[tokenId] = address(0);
        
        _balances[from]--;
        _balances[to]++;
        _owners[tokenId] = to;
        
        emit Transfer(from, to, tokenId);
    }

    // Internal helper to check authorization
    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view returns (bool) {
        address tokenOwner = ownerOf(tokenId);
        return (spender == tokenOwner || 
                getApproved(tokenId) == spender || 
                isApprovedForAll(tokenOwner, spender));
    }

    // Burn an NFT
    function burn(uint256 tokenId) public {
        require(_isApprovedOrOwner(msg.sender, tokenId), "ERC721: not authorized");
        address tokenOwner = ownerOf(tokenId);
        
        // Clear approval
        _tokenApprovals[tokenId] = address(0);
        
        _balances[tokenOwner]--;
        delete _owners[tokenId];
        
        emit Transfer(tokenOwner, address(0), tokenId);
    }

    // Returns the metadata URI for a specific token (e.g., "https://mysite.com/nft/0")
function tokenURI(uint256 tokenId) public view returns (string memory) {
    require(_owners[tokenId] != address(0), "ERC721: token doesn't exist");
    
    if (bytes(_baseTokenUri).length == 0) {
        return "";
    }
    
    return string(abi.encodePacked(_baseTokenUri, toString(tokenId)));
}

// Set the base URI for all token metadata
function setBaseURI(string memory baseURI) public {
    require(msg.sender == owner, "ERC721: only owner can set URI");
    _baseTokenUri = baseURI;
}

// Helper: converts uint256 to string
function toString(uint256 value) internal pure returns (string memory) {
    if (value == 0) {
        return "0";
    }
    
    uint256 temp = value;
    uint256 digits;
    while (temp != 0) {
        digits++;
        temp /= 10;
    }
    
    bytes memory buffer = new bytes(digits);
    while (value != 0) {
        digits -= 1;
        // Safe: value % 10 is always 0-9, so max is 48 + 9 = 57
        // forge-lint: disable-next-line(unsafe-typecast)
        buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
        value /= 10;
    }
    
    return string(buffer);
}
}