// SPDX-License-Identifier: MIT
// 05-SimpleToken.sol — FULL EXAMPLE, a simple token (your own coin).
// Paste into Remix, compile with Solidity 0.8.20+, deploy, and try it.
//
// WHAT IT DOES:
//   - Creates a fixed supply of tokens and gives them all to the deployer.
//   - Anyone can transfer tokens, approve someone else to spend on their behalf,
//     and check balances — the same three actions every real token (ERC-20) has.
//   - No imports, so you can copy-paste this one file and it just works.
//
// COMPLEX USAGE, SIMPLY: mapping + allowance + events, the core of DeFi.

pragma solidity ^0.8.20;

contract SimpleToken {
    string public name = "Study Token";
    string public symbol = "STUDY";
    uint8 public decimals = 18;
    uint256 public totalSupply;

    // balances: who owns how many tokens
    mapping(address => uint256) public balanceOf;
    // allowance: owner -> spender -> how many the spender may use
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    error InsufficientBalance(uint256 requested, uint256 available);
    error InsufficientAllowance(uint256 requested, uint256 available);

    // Deploy with the initial supply, e.g. 1000000 (1 million tokens, 18 decimals).
    constructor(uint256 _initialSupply) {
        totalSupply = _initialSupply * 10 ** decimals;
        balanceOf[msg.sender] = totalSupply;
        emit Transfer(address(0), msg.sender, totalSupply);
    }

    // Send tokens to someone else.
    function transfer(address _to, uint256 _amount) public returns (bool) {
        _move(msg.sender, _to, _amount);
        return true;
    }

    // Let someone else spend up to _amount of YOUR tokens (e.g. a shop / a dApp).
    function approve(address _spender, uint256 _amount) public returns (bool) {
        allowance[msg.sender][_spender] = _amount;
        emit Approval(msg.sender, _spender, _amount);
        return true;
    }

    // Spend tokens on someone else's behalf, using an allowance they gave you.
    function transferFrom(address _from, address _to, uint256 _amount) public returns (bool) {
        if (allowance[_from][msg.sender] < _amount) {
            revert InsufficientAllowance(_amount, allowance[_from][msg.sender]);
        }
        allowance[_from][msg.sender] -= _amount;
        _move(_from, _to, _amount);
        return true;
    }

    // INTERNAL helper — the one place balances actually change.
    // Reused by transfer() and transferFrom(), so the rule is written once.
    function _move(address _from, address _to, uint256 _amount) internal {
        if (balanceOf[_from] < _amount) {
            revert InsufficientBalance(_amount, balanceOf[_from]);
        }
        balanceOf[_from] -= _amount;
        balanceOf[_to] += _amount;
        emit Transfer(_from, _to, _amount);
    }
}

// TRY THIS IN REMIX:
//   1. Deploy with _initialSupply = 1000000. balanceOf(<your address>) = 1,000,000 STUDY.
//   2. Call transfer(<a second address>, 100 * 10**18) — that address now has 100 STUDY.
//      (In Remix, switch the Account dropdown to act as the second address.)
//   3. As the second address, call approve(<your address>, 50 * 10**18).
//   4. Switch back, call transferFrom(<second address>, <your address>, 50 * 10**18).
//      It works only because of the allowance in step 3 — try a bigger amount and it fails.
