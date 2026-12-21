# Codebase — Learn the Language of Blockchain Apps (dApps)

The language used to write most blockchain apps / dApps on Ethereum is **Solidity**.

Solidity is the language for **smart contracts** — small programs that live on the
blockchain, run exactly as written, and cannot be changed after deployment.
The front end of a dApp is usually plain **JavaScript + ethers.js** (file `06-Frontend.js`),
which talks to the smart contract in the browser.

> Learning only — these examples are for teaching and practice.
> Do not deploy them with real money on mainnet without a security audit.

## How to use — copy, paste, run

1. Open [Remix IDE](https://remix.ethereum.org) in your browser — no install needed.
2. Create a new file, paste in any `.sol` file from this folder.
3. Click **Compile** (Solidity compiler `0.8.20` or newer).
4. Go to **Deploy & Run**, pick the contract, click **Deploy**.
5. Call its functions in Remix and watch the events / return values.

All files are self-contained — no imports, no extra setup.
Start at `01`, then `02`, `03`, then the full examples in `04` and `05`.

## Files

| File | What you learn |
|---|---|
| `01-Basics.sol` | Contract, state variables, constructor, functions, events — the smallest complete contract |
| `02-VariablesAndTypes.sol` | `uint`, `address`, `string`, `bool`, `mapping`, arrays, `struct`, `enum`, constants |
| `03-FunctionsModifiersErrors.sol` | `view` / `pure` / `payable`, visibility, modifiers, `require`, custom errors |
| `04-DonationTracker.sol` | **Full example** — the donation tracker from the study app, as a real smart contract: donate, spend, refuse overspends, follow a donation rupee-by-rupee |
| `05-SimpleToken.sol` | **Full example** — a simple token (like a coin): mint, transfer, approve, allowance |
| `06-Frontend.js` | JavaScript (ethers.js v6) — connect a wallet, read the chain, donate, listen for events |

## The 5 fundamentals (in plain English)

1. **Variables** — data that lives on the chain. `uint256 totalDonated;` is stored
   forever, not in memory. Changing it costs gas.
2. **Functions** — actions. `function donate() public payable { ... }`
   `payable` means "this function can receive ETH".
3. **Events** — a receipt the contract writes to the chain.
   `emit Donated(donor, amount);` — anyone can read it later.
4. **Mappings** — a dictionary. `mapping(address => uint256) public donatedBy;`
   looks up how much one address donated, in one step.
5. **Modifiers / `require`** — the rules. `require(amount > 0, "Amount must be > 0");`
   stops a bad call and refunds the gas left over.

## `04-DonationTracker.sol` — how it maps to the demo app

| Demo app (in `index.html`) | Smart contract |
|---|---|
| Donate ₹500 | `donate("Priya") payable` — sends ETH, records a `Donation` block |
| Record a spend | `spend(...)` — only the owner can do it, and only up to the pool balance |
| Spend beyond the pool is refused | `require(amount <= poolBalance(), "Spend exceeds pool")` |
| Verify the chain in one tap | Every donation/spend is an event + a struct you can read back with `getDonation(i)` |
| Follow ₹5,000 from Priya to notebooks | `followDonation(donationId)` returns the spends that donation funded |

Note: the contract uses **ETH (wei)** because blockchains settle in crypto.
The study-app demo uses rupees to keep the idea simple. The logic is identical —
only the currency unit changes. To track rupees, store `amountInRupees` as a plain
`uint256` and remove `payable` / `msg.value` (see the comment in `04`).

## Next steps

- Change the numbers in `01` and `02`, redeploy, and see the values change.
- In `04`, try donating, then try a spend bigger than the pool — watch it fail.
- In `05`, mint tokens to a friend's address and transfer some back.
- Then connect `06-Frontend.js` to a contract you deployed, and you have a real dApp.
