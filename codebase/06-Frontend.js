// 06-Frontend.js — JavaScript for a dApp front end (ethers.js v6).
// This is the other half of a blockchain app: the smart contract is the back end,
// this code is how a web page talks to it. Copy-paste, fill in your contract
// address + ABI, and it works.
//
// Install once in your project:  npm install ethers
// In the browser, use a bundler or:  <script type="module"> import { ethers } from "ethers"; ...
//
// Replace these two values with YOUR deployed contract (from Remix):
//   CONTRACT_ADDRESS — the address Remix showed after Deploy
//   CONTRACT_ABI ..... copy it from Remix > Compilation Details > ABI (paste as JSON)

import { ethers } from "ethers";

const CONTRACT_ADDRESS = "0xYourDeployedDonationTrackerAddress";
const CONTRACT_ABI = [
  // Only the functions / events this page uses — paste the full ABI for a real app.
  "function donate(string _donorName) payable returns (uint256)",
  "function poolBalance() view returns (uint256)",
  "function totalDonated() view returns (uint256)",
  "function getDonation(uint256 _id) view returns (address, string, uint256, uint256)",
  "function donationCount() view returns (uint256)",
  "event Donated(uint256 indexed donationId, address indexed donor, string donorName, uint256 amount)",
];

// 1. CONNECT A WALLET (MetaMask) — the "Sign in" of a dApp.
async function connectWallet() {
  if (!window.ethereum) throw new Error("Install MetaMask first");
  const provider = new ethers.BrowserProvider(window.ethereum);
  await provider.send("eth_requestAccounts", []); // asks the user to connect
  const signer = await provider.getSigner();
  console.log("Connected as:", await signer.getAddress());
  return { provider, signer };
}

// 2. READ FROM THE CHAIN — free, no wallet needed, just a provider.
async function readPool(provider) {
  const contract = new ethers.Contract(CONTRACT_ADDRESS, CONTRACT_ABI, provider);
  const pool = await contract.poolBalance();
  const total = await contract.totalDonated();
  const count = await contract.donationCount();
  console.log("Pool:", ethers.formatEther(pool), "ETH");
  console.log("Total donated:", ethers.formatEther(total), "ETH");
  console.log("Donations so far:", count.toString());
  return { pool, total, count };
}

// 3. WRITE TO THE CHAIN — needs a signer; the user approves it in MetaMask.
async function donate(signer, donorName, amountInEth) {
  const contract = new ethers.Contract(CONTRACT_ADDRESS, CONTRACT_ABI, signer);
  const tx = await contract.donate(donorName, {
    value: ethers.parseEther(amountInEth), // "0.05" -> 0.05 ETH in wei
  });
  console.log("Sent, waiting...", tx.hash);
  await tx.wait(); // wait until the block confirms it
  console.log("Donation confirmed!");
}

// 4. LISTEN FOR EVENTS — live updates, no refresh needed.
async function listenForDonations(provider) {
  const contract = new ethers.Contract(CONTRACT_ADDRESS, CONTRACT_ABI, provider);
  contract.on("Donated", (donationId, donor, donorName, amount) => {
    console.log(`New donation #${donationId}: ${donorName} gave ${ethers.formatEther(amount)} ETH`);
  });
}

// Example flow — run these in your page, e.g. on button clicks:
//   const { provider, signer } = await connectWallet();
//   await readPool(provider);
//   await donate(signer, "Priya", "0.05");
//   await listenForDonations(provider);
