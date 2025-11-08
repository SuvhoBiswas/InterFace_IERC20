// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SafeDestroy {
    address public owner;

    event Deposited(address indexed sender, uint256 amount);
    event Destroyed(address indexed by, address indexed beneficiary, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    constructor() payable {
        owner = msg.sender;
    }

    // Receive Ether
    receive() external payable {
        emit Deposited(msg.sender, msg.value);
    }

    // Allow owner to withdraw normally
    function withdraw(uint256 amount) external onlyOwner {
        require(address(this).balance >= amount, "Insufficient balance");
        payable(owner).transfer(amount);
    }

    // Emergency: destroy contract and send all ETH to owner
    function destroyAndSendToOwner() external onlyOwner {
        uint256 balanceBefore = address(this).balance;
        // Emit event BEFORE destruction (logs remain readable)
        emit Destroyed(msg.sender, owner, balanceBefore);

        // selfdestruct will send all funds to `owner` and remove contract code/storage
        selfdestruct(payable(owner));
    }

    // Emergency: destroy contract and send all ETH to a beneficiary
    function destroyAndSendTo(address payable beneficiary) external onlyOwner {
        require(beneficiary != address(0), "Invalid beneficiary");
        uint256 balanceBefore = address(this).balance;
        emit Destroyed(msg.sender, beneficiary, balanceBefore);
        selfdestruct(beneficiary);
    }

    // Helper: read contract balance
    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
