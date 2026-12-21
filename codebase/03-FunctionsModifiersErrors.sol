// SPDX-License-Identifier: MIT
// 03-FunctionsModifiersErrors.sol — functions, visibility, modifiers, errors.
// Paste into Remix, compile with Solidity 0.8.20+, deploy, and try it.
//
// FUNDAMENTALS IN THIS FILE:
//   - visibility: public / external / internal / private
//   - view ....... reads state, changes nothing, free to call
//   - pure ....... reads nothing, only calculates
//   - payable .... can receive ETH
//   - modifier ... a reusable rule checked before a function runs
//   - require / custom error ... stop a bad call, with a clear reason

pragma solidity ^0.8.20;

contract FunctionsModifiersErrors {
    address public owner;
    uint256 public balance;
    bool public paused;

    // CUSTOM ERRORS — cheaper and clearer than require strings.
    error NotOwner();
    error ContractPaused();
    error AmountMustBePositive();
    error InsufficientBalance(uint256 requested, uint256 available);

    // MODIFIER — a rule reused by many functions.
    // The "_;" means "now run the function itself".
    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier whenNotPaused() {
        if (paused) revert ContractPaused();
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    // PUBLIC + PAYABLE: anyone can send ETH in.
    function deposit() public payable whenNotPaused {
        if (msg.value == 0) revert AmountMustBePositive();
        balance += msg.value;
    }

    // EXTERNAL + onlyOwner: only callable from outside, only by the owner.
    function withdraw(uint256 _amount) external onlyOwner whenNotPaused {
        if (_amount > balance) {
            revert InsufficientBalance(_amount, balance);
        }
        balance -= _amount;
        // send ETH to the owner. "payable(owner)" converts address -> payable.
        payable(owner).transfer(_amount);
    }

    // VIEW: reads state, changes nothing.
    function getBalance() public view returns (uint256) {
        return balance;
    }

    // PURE: reads nothing at all, just calculates. Free to call.
    function add(uint256 _a, uint256 _b) public pure returns (uint256) {
        return _a + _b;
    }

    // INTERNAL: only this contract (and children) can call it.
    function _double(uint256 _x) internal pure returns (uint256) {
        return _x * 2;
    }

    // PRIVATE: only this contract, not even children.
    function _secret() private pure returns (string memory) {
        return "only inside this contract";
    }

    // Toggle pause — onlyOwner, so students cannot pause your contract.
    function setPaused(bool _paused) public onlyOwner {
        paused = _paused;
    }
}

// TRY THIS IN REMIX:
//   1. Deploy, then call deposit() with 0.05 ETH — balance becomes 0.05 ETH.
//   2. Call withdraw(1 ether) — it FAILS with InsufficientBalance(1 ether, 0.05 ether).
//   3. Call withdraw(0.02 ether) — it succeeds, balance drops to 0.03 ETH.
//   4. Call setPaused(true), then deposit() — it FAILS with ContractPaused.
//   5. Call add(40, 2) — returns 42, and it costs no gas (pure).
