// SPDX-License-Identifier: MIT
// 04-DonationTracker.sol — FULL EXAMPLE, the donation tracker from the study app.
// Paste into Remix, compile with Solidity 0.8.20+, deploy, and try it.
//
// WHAT IT DOES (same logic as the demo in index.html):
//   - Anyone donates ETH; each donation is recorded as a struct + an event.
//   - Only the owner records spends, and only up to the money actually in the pool.
//     A spend bigger than the pool is REFUSED — exactly like the demo app.
//   - Anyone can verify the ledger and follow one donation to the spends it funded.
//
// NOTE ON CURRENCY: blockchains settle in crypto, so this contract uses ETH.
// The study-app demo uses rupees to keep the idea simple. The logic is identical.
// To track rupees instead, store amountInRupees as a plain uint256 and remove
// "payable" / "msg.value" — the checks, structs and events stay the same.

pragma solidity ^0.8.20;

contract DonationTracker {
    address public owner;

    // ---- DATA ----
    struct Donation {
        address donor;
        string donorName;
        uint256 amount;      // in wei (1 ETH = 1e18 wei)
        uint256 timestamp;
    }

    struct Spend {
        uint256 donationId;  // which donation funded this spend
        string purpose;      // e.g. "Notebooks for Class 5"
        uint256 amount;
        uint256 timestamp;
    }

    Donation[] public donations;
    Spend[] public spends;

    // How much of each donation has already been spent (donationId -> wei).
    mapping(uint256 => uint256) public spentFromDonation;

    // ---- EVENTS: the public, verifiable receipt for every action ----
    event Donated(uint256 indexed donationId, address indexed donor, string donorName, uint256 amount);
    event Spent(uint256 indexed donationId, string purpose, uint256 amount);

    error NotOwner();
    error AmountMustBePositive();
    error SpendExceedsPool(uint256 requested, uint256 available);
    error SpendExceedsDonation(uint256 requested, uint256 remainingInDonation);

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    // ---- 1. DONATE: anyone, any amount, recorded forever ----
    function donate(string memory _donorName) public payable returns (uint256 donationId) {
        if (msg.value == 0) revert AmountMustBePositive();
        donationId = donations.length;
        donations.push(Donation({
            donor: msg.sender,
            donorName: _donorName,
            amount: msg.value,
            timestamp: block.timestamp
        }));
        emit Donated(donationId, msg.sender, _donorName, msg.value);
    }

    // ---- 2. POOL BALANCE: total donated minus total spent ----
    function poolBalance() public view returns (uint256) {
        return address(this).balance;
    }

    function totalDonated() public view returns (uint256 total) {
        for (uint256 i = 0; i < donations.length; i++) total += donations[i].amount;
    }

    function totalSpent() public view returns (uint256 total) {
        for (uint256 i = 0; i < spends.length; i++) total += spends[i].amount;
    }

    // ---- 3. SPEND: only owner, only from one donation, never more than is left ----
    function spend(uint256 _donationId, string memory _purpose, uint256 _amount)
        public
        onlyOwner
        returns (uint256 spendId)
    {
        if (_amount == 0) revert AmountMustBePositive();
        if (_amount > poolBalance()) {
            revert SpendExceedsPool(_amount, poolBalance());
        }
        uint256 remainingInDonation = donations[_donationId].amount - spentFromDonation[_donationId];
        if (_amount > remainingInDonation) {
            revert SpendExceedsDonation(_amount, remainingInDonation);
        }
        spentFromDonation[_donationId] += _amount;
        spendId = spends.length;
        spends.push(Spend({
            donationId: _donationId,
            purpose: _purpose,
            amount: _amount,
            timestamp: block.timestamp
        }));
        emit Spent(_donationId, _purpose, _amount);
        // Actually pay the money out to the owner (the charity) in this simple version.
        payable(owner).transfer(_amount);
    }

    // ---- 4. VERIFY + FOLLOW: read-only, free to call ----
    function donationCount() public view returns (uint256) { return donations.length; }
    function spendCount() public view returns (uint256) { return spends.length; }

    function getDonation(uint256 _id)
        public
        view
        returns (address donor, string memory donorName, uint256 amount, uint256 timestamp)
    {
        Donation memory d = donations[_id];
        return (d.donor, d.donorName, d.amount, d.timestamp);
    }

    // Follow one donation: return every spend it funded, rupee-by-rupee (wei-by-wei).
    // Copy-paste pattern: loop, filter by id, collect into a memory array.
    function followDonation(uint256 _donationId) public view returns (Spend[] memory result) {
        uint256 count = 0;
        for (uint256 i = 0; i < spends.length; i++) {
            if (spends[i].donationId == _donationId) count++;
        }
        result = new Spend[](count);
        uint256 j = 0;
        for (uint256 i = 0; i < spends.length; i++) {
            if (spends[i].donationId == _donationId) {
                result[j] = spends[i];
                j++;
            }
        }
    }
}

// TRY THIS IN REMIX (the exact demo from the study app):
//   1. Deploy. Call donate("Priya") with 0.05 ETH in the Value box — donationId 0.
//   2. Call donate("Arjun") with 0.03 ETH — donationId 1. poolBalance() is now 0.08 ETH.
//   3. Call spend(0, "Notebooks", 0.02 ether) — succeeds. followDonation(0) shows it.
//   4. Call spend(0, "Too much", 1 ether) — FAILS with SpendExceedsPool. The pool is protected.
//   5. Call getDonation(0), totalDonated(), totalSpent() — the whole ledger, verifiable by anyone.
