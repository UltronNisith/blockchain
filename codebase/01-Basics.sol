// SPDX-License-Identifier: MIT
// 01-Basics.sol — the smallest complete smart contract.
// Paste into Remix, compile with Solidity 0.8.20+, deploy, and try it.
//
// FUNDAMENTALS IN THIS FILE:
//   - contract ......... a program that lives on the blockchain
//   - state variable ... data stored ON the chain (costs gas to change)
//   - constructor ...... runs once, when the contract is deployed
//   - function ......... an action anyone (or only the owner) can call
//   - event ............ a receipt written to the chain, anyone can read it

pragma solidity ^0.8.20;

contract HelloBlockchain {
    // STATE VARIABLES — stored on the chain, visible to everyone.
    string public message;          // a piece of text
    uint256 public totalUpdates;    // a number (uint256 = 0 to 2^256-1)
    address public owner;           // an account address (0x...)

    // EVENT — like a log line. Front ends listen for this.
    event MessageChanged(string newMessage, address changedBy);

    // CONSTRUCTOR — runs ONCE at deploy time.
    constructor(string memory _firstMessage) {
        message = _firstMessage;
        owner = msg.sender; // msg.sender = whoever deployed the contract
    }

    // FUNCTION — changes state, so it costs gas.
    // "public" means anyone can call it.
    function setMessage(string memory _newMessage) public {
        message = _newMessage;
        totalUpdates = totalUpdates + 1; // or: totalUpdates += 1;
        emit MessageChanged(_newMessage, msg.sender);
    }

    // READ-ONLY FUNCTION — "view" means it only reads, never changes state.
    // Calling a view function is free (no gas) when you just read it.
    function getSummary() public view returns (string memory, uint256, address) {
        return (message, totalUpdates, owner);
    }
}

// TRY THIS IN REMIX:
//   1. Deploy with _firstMessage = "Hello, students!"
//   2. Call message() — it returns "Hello, students!"
//   3. Call setMessage("Blockchain is a shared notebook") — then call message() again.
//   4. Check the transaction logs — you will see a MessageChanged event.
