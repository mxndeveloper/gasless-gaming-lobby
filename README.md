# Gasless Gaming Lobby (ERC-4337 + Paymaster)

A smart‑contract lobby where players join **without holding any ETH**.
A paymaster sponsors the gas, demonstrating how ERC‑4337 Account Abstraction
removes the biggest UX barrier in web3 games: gas fees.

**Deployed to Arbitrum Sepolia (coming soon):** `0x…`

---

## 🧠 Why Account Abstraction Matters for Games

| Traditional Web3 Game | With ERC‑4337 + Paymaster |
|------------------------|----------------------------|
| Player must buy ETH before playing | Player joins instantly; gas is sponsored |
| One lost private key = all assets gone | Smart accounts support social recovery |
| Every action requires a wallet popup | Session keys allow seamless gameplay |

---

## 🛠 Tech Stack

- **Solidity** ^0.8.20
- **ERC‑4337** (EntryPoint, Paymaster, PackedUserOperation)
- **OpenZeppelin** (cryptography)
- **Hardhat** + Ethers v6
- **Local mocks** for EntryPoint & Smart Wallet (zero external dependencies)

---

## 📁 Project Structure
contracts/
Lobby.sol # Simple lobby with join()
GaslessPaymaster.sol # Sponsors gas for join operations
mocks/
MockEntryPoint.sol # IEntryPoint mock with fallback for ERC‑165
MockAccountFactory.sol # Deploys MinimalAccount wallets
test/
Lobby.test.js # Full gasless join simulation
scripts/
localDemo.js # (optional) interactive walkthrough
hardhat.config.js

---

## 🔒 Security & Design Decisions

| Design Choice | Why |
|---------------|-----|
| **Standalone Paymaster** (not inherited from `BasePaymaster`) | Avoids interface‑check pitfalls; gives full control over validation logic |
| **Off‑chain signature verification** | The paymaster signs the UserOperation hash; the paymaster verifies it on‑chain — no on‑chain private keys |
| **Mock EntryPoint** with ERC‑165 fallback | Guarantees `supportsInterface` works during paymaster deployment without depending on the real EntryPoint |
| **Direct wallet deployment** | Eliminates factory‑assembly risks; the wallet bytecode is exactly what was compiled |

---

## 🧪 Running the Project

```bash
npm install
npx hardhat compile
npx hardhat test                  # 1 test – gasless join