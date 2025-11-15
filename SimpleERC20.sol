// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SimpleERC20 - minimal ERC20 implementation (no OpenZeppelin)
contract SimpleERC20 {
    // ERC20 metadata
    string public name;
    string public symbol;
    uint8 public decimals;

    // totalsupply এবং balance/allowance mappings
    uint256 private _totalSupply;
    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;

    // Events (ERC20 standard)
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    // Constructor - initial token supply minted to deployer
    constructor(string memory _name, string memory _symbol, uint8 _decimals, uint256 initialSupply) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
        // mint initialSupply * 10**decimals to deployer
        _mint(msg.sender, initialSupply * (10 ** uint256(decimals)));
    }

    // ---------- ERC20 read functions ----------
    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    function allowance(address owner, address spender) public view returns (uint256) {
        return _allowances[owner][spender];
    }

    // ---------- ERC20 write functions ----------
    function transfer(address to, uint256 amount) public returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        _approve(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        uint256 currentAllowance = _allowances[from][msg.sender];
        require(currentAllowance >= amount, "ERC20: transfer amount exceeds allowance");
        _transfer(from, to, amount);
        unchecked { // safe because require checked
            _approve(from, msg.sender, currentAllowance - amount);
        }
        return true;
    }

    // ---------- Internal helpers ----------
    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "ERC20: transfer from zero address");
        require(to != address(0), "ERC20: transfer to zero address");
        uint256 senderBalance = _balances[from];
        require(senderBalance >= amount, "ERC20: transfer amount exceeds balance");

        unchecked {
            _balances[from] = senderBalance - amount;
        }
        _balances[to] += amount;

        emit Transfer(from, to, amount);
    }

    function _mint(address account, uint256 amount) internal {
        require(account != address(0), "ERC20: mint to zero address");
        _totalSupply += amount;
        _balances[account] += amount;
        emit Transfer(address(0), account, amount);
    }

    function _approve(address owner, address spender, uint256 amount) internal {
        require(owner != address(0), "ERC20: approve from zero address");
        require(spender != address(0), "ERC20: approve to zero address");
        _allowances[owner][spender] = amount;
        emit Approval(owner, spender, amount);
    }

    // optional: allow contract owner to mint more (you can remove/comment out if not wanted)
    // NOTE: for simplicity no access control shown here; in production add onlyOwner modifier.
    function mint(address to, uint256 amount) public {
        _mint(to, amount);
    }
}
