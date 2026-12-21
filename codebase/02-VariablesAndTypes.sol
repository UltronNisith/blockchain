// SPDX-License-Identifier: MIT
// 02-VariablesAndTypes.sol — variables, types, mappings, arrays, structs, enums.
// Paste into Remix, compile with Solidity 0.8.20+, deploy, and try it.
//
// FUNDAMENTALS IN THIS FILE:
//   - value types: uint, address, bool, string
//   - mapping ...... a dictionary: key -> value, looked up in one step
//   - array ........ an ordered list
//   - struct ....... a custom record (like a row in a table)
//   - enum ......... a small list of named states

pragma solidity ^0.8.20;

contract VariablesAndTypes {
    // ---- VALUE TYPES (one value each) ----
    uint256 public totalDonations;      // whole number, never negative
    uint256 public constant MAX_DONATION = 100 ether; // constant: never changes
    address public immutable charity;   // immutable: set once in constructor
    string public campaignName = "Books for Students";
    bool public isActive = true;

    // ---- ENUM: a named state ----
    enum CampaignStatus { Open, Paused, Closed }
    CampaignStatus public status = CampaignStatus.Open;

    // ---- STRUCT: a custom record ----
    struct Donor {
        string name;
        uint256 totalGiven;
        bool isRegistered;
    }

    // ---- MAPPING: address -> Donor record ----
    mapping(address => Donor) public donors;

    // ---- ARRAY: ordered list of donor addresses ----
    address[] public donorList;

    constructor() {
        charity = msg.sender;
    }

    // Register a donor (writes a struct into the mapping + the array).
    function registerDonor(string memory _name) public {
        require(!donors[msg.sender].isRegistered, "Already registered");
        donors[msg.sender] = Donor({name: _name, totalGiven: 0, isRegistered: true});
        donorList.push(msg.sender);
    }

    // Record a donation for the caller. "payable" = this function receives ETH.
    function donate() public payable {
        require(status == CampaignStatus.Open, "Campaign is not open");
        require(msg.value > 0, "Send some ETH");
        require(msg.value <= MAX_DONATION, "Donation too large");
        donors[msg.sender].totalGiven += msg.value;
        totalDonations += msg.value;
    }

    // Read helpers — view functions are free to call.
    function donorCount() public view returns (uint256) {
        return donorList.length;
    }

    function getDonor(address _donor)
        public
        view
        returns (string memory name, uint256 totalGiven, bool isRegistered)
    {
        Donor memory d = donors[_donor];
        return (d.name, d.totalGiven, d.isRegistered);
    }
}

// TRY THIS IN REMIX:
//   1. Deploy, then call registerDonor("Priya").
//   2. Call donors(<your address>) — you get Priya's record back.
//   3. Call donate() with 0.01 ETH in the Value box — totalDonations goes up.
//   4. Call donorCount() and getDonor(<your address>) to see the stored data.
