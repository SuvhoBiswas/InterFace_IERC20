// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// -----------------------------------------------------------------------
//                     IERC20 INTERFACE
// -----------------------------------------------------------------------
interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address to, uint256 amount) external returns (bool);

    function allowance(address owner, address spender)
        external
        view
        returns (uint256);

    function approve(address spender, uint256 amount)
        external
        returns (bool);

    function transferFrom(address from, address to, uint256 amount)
        external
        returns (bool);

    // Events
    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 amount);
}

// -----------------------------------------------------------------------
//                 ERC20 IMPLEMENTATION FROM IERC20
// -----------------------------------------------------------------------
contract MyERC20 is IERC20 {
    string public name = "MyToken";
    string public symbol = "MTK";
    uint8 public decimals = 18;

    uint256 private _totalSupply;
    address public owner;

    // balances
    mapping(address => uint256) private _balances;

    // allowance: owner → spender → amount
    mapping(address => mapping(address => uint256)) private _allowances;

    // Constructor
    constructor() {
        owner = msg.sender;
    }

    // Modifier
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    // ------------------- ERC20 Functions -------------------

    function totalSupply() external view override returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account)
        external
        view
        override
        returns (uint256)
    {
        return _balances[account];
    }

    function transfer(address to, uint256 amount)
        external
        override
        returns (bool)
    {
        require(_balances[msg.sender] >= amount, "Not enough balance");
        require(to != address(0), "Invalid address");

        _balances[msg.sender] -= amount;
        _balances[to] += amount;

        emit Transfer(msg.sender, to, amount);
        return true;
    }

    function allowance(address ownerAddr, address spender)
        external
        view
        override
        returns (uint256)
    {
        return _allowances[ownerAddr][spender];
    }

    function approve(address spender, uint256 amount)
        external
        override
        returns (bool)
    {
        require(spender != address(0), "Invalid spender");

        _allowances[msg.sender][spender] = amount;

        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount)
        external
        override
        returns (bool)
    {
        uint256 currentAllowance = _allowances[from][msg.sender];
        require(currentAllowance >= amount, "Allowance too low");
        require(_balances[from] >= amount, "Balance too low");
        require(to != address(0), "Invalid address");

        // transfer logic
        _balances[from] -= amount;
        _balances[to] += amount;

        // reduce allowance
        _allowances[from][msg.sender] = currentAllowance - amount;

        emit Transfer(from, to, amount);
        return true;
    }

    // ------------------- Mint / Burn -------------------

    function mint(address to, uint256 amount)
        external
        onlyOwner
        returns (bool)
    {
        require(to != address(0), "Invalid address");

        _totalSupply += amount;
        _balances[to] += amount;

        emit Transfer(address(0), to, amount);
        return true;
    }

    function burn(uint256 amount)
        external
        returns (bool)
    {
        require(_balances[msg.sender] >= amount, "Not enough balance");

        _balances[msg.sender] -= amount;
        _totalSupply -= amount;

        emit Transfer(msg.sender, address(0), amount);
        return true;
    }

    function burnFrom(address from, uint256 amount)
        external
        returns (bool)
    {
        uint256 currentAllowance = _allowances[from][msg.sender];
        require(currentAllowance >= amount, "Allowance too low");
        require(_balances[from] >= amount, "Balance too low");

        _balances[from] -= amount;
        _totalSupply -= amount;

        _allowances[from][msg.sender] = currentAllowance - amount;

        emit Transfer(from, address(0), amount);
        return true;
    }
}
