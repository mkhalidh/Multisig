# Multisignature Wallet — 2-of-3 Approval System

## 1. Introduction

A Multisignature Wallet is a smart contract wallet that requires approval from multiple owners before executing a transaction.

Instead of allowing one person to control the wallet, multiple owners share control over its funds.

In this project, we implement a 2-of-3 Multisignature Wallet.

This means:

- The wallet has three different owners.
- At least two owners must approve a payment.
- One approval is not sufficient.
- Each owner can approve a transaction only once.
- A completed transaction cannot be executed again.

## 2. Project Objective

The objective of this assignment is to build a Multisignature Wallet using Solidity and Remix IDE.

We will:

1. Create a wallet with three owners.
2. Allow an owner to submit a payment proposal.
3. Require two different owners to approve the proposal.
4. Execute the payment after receiving two approvals.
5. Confirm that one approval is insufficient.
6. Confirm that the same payment cannot be executed twice.

## 3. Technologies Used

- Solidity
- Remix IDE
- MetaMask
- Ethereum Smart Contracts

## 4. Smart Contract Explanation

### 4.1 owners

The `owners` array stores the three wallet owners.

Each owner is represented by a different Ethereum address.

### 4.2 REQUIRED_APPROVALS

This constant is set to `2`.

It defines how many approvals are required before a transaction can execute.

Since the wallet has three owners, two approvals are sufficient.

### 4.3 constructor()

The constructor receives three owner addresses when the contract is deployed.

It checks that:

- None of the addresses is zero.
- All three addresses are different.

### 4.4 onlyOwner Modifier

This modifier restricts wallet operations to registered owners.

If someone who is not an owner tries to call a protected function, the transaction is rejected.

### 4.5 submitTransaction()

This function creates a new payment proposal.

It receives:

- Recipient address
- ETH amount in wei

It adds the transaction to the transactions array.

Submitting a transaction does not automatically count as an approval.

### 4.6 confirmTransaction()

This function allows an owner to approve a proposed transaction.

It checks:

- Whether the transaction exists.
- Whether it has already been executed.
- Whether the owner has already approved it.

If all conditions pass, the approval is recorded and the approval count increases.

### 4.7 executeTransaction()

This function executes a payment.

It checks:

1. Whether the transaction exists.
2. Whether it has already been executed.
3. Whether at least two approvals have been received.
4. Whether the wallet has enough ETH.

If all checks pass, the contract transfers ETH to the recipient.

The transaction is marked as executed before the external payment call. This prevents the same transaction from being executed again.

### 4.8 approved Mapping

The `approved` mapping records whether a particular owner has approved a particular transaction.

It prevents the same owner from approving the same transaction multiple times.

### 4.9 receive()

The `receive()` function allows the wallet contract to receive ETH.

We use it to fund the wallet before executing payments.

## 5. Deployment in Remix IDE

1. Open Remix IDE.
2. Create a file named `MultiSigWallet.sol`.
3. Paste the Solidity contract.
4. Open Solidity Compiler.
5. Select compiler version `0.8.20` or a compatible version.
6. Compile the contract.
7. Open Deploy & Run Transactions.
8. Select `Injected Provider - MetaMask`.
9. Connect MetaMask.
10. Enter three different wallet addresses in the constructor:
    - Owner A
    - Owner B
    - Owner C
11. Click Deploy.
12. Confirm the deployment transaction in MetaMask.

The wallet contract is now deployed with three owners.

## 6. Funding the Wallet

The wallet needs ETH before it can send a payment.

1. Copy the deployed contract address.
2. Open MetaMask.
3. Send test ETH to the deployed contract address.
4. Confirm the transaction.

The contract receives ETH through its `receive()` function.

## 7. Testing the Multisignature Wallet

For testing, we use four different accounts:

- Wallet A: Owner 1
- Wallet B: Owner 2
- Wallet C: Owner 3
- Wallet D: Payment recipient

### Test 1: Submit a Transaction

Connect Wallet A in Remix.

Call:

`submitTransaction(recipientAddress, 1000000000000000)`

This creates a payment proposal for `0.001 ETH`.

**Expected Result:**

- Transaction ID: `0`
- Approval Count: `0`
- Executed: `false`

### Test 2: One Approval Is Insufficient

Connect Wallet A and call:

`confirmTransaction(0)`

**Expected Result:**

- Approval Count: `1`
- Executed: `false`

Now call:

`executeTransaction(0)`

**Expected Result:**

The transaction is rejected with:

`Not enough approvals`

This proves that one approval is insufficient.

### Test 3: Second Owner Approves

Switch to Wallet B.

Call:

`confirmTransaction(0)`

**Expected Result:**

- Approval Count: `2`
- Executed: `false`

Now call:

`executeTransaction(0)` using either Owner A or Owner B.

**Expected Result:**

- Transaction succeeds.
- 0.001 ETH is transferred to Wallet D.
- Executed becomes `true`.

### Test 4: Duplicate Approval

Switch back to Wallet A.

Call:

`confirmTransaction(0)` again.

**Expected Result:**

The transaction is rejected with:

`Already approved`

This confirms that one owner cannot approve the same transaction twice.

### Test 5: Execute the Same Transaction Again

After successful execution, call:

`executeTransaction(0)` again.

**Expected Result:**

The transaction is rejected with:

`Already executed`

This confirms that a completed payment can only execute once.

## 8. Expected Results Summary

| Test | Expected Result |
|---|---|
| Submit payment proposal | Success |
| First owner approves | Approval count = 1 |
| Execute with one approval | Rejected |
| Second owner approves | Approval count = 2 |
| Execute with two approvals | Success |
| Same owner approves again | Rejected |
| Execute completed payment again | Rejected |

## 9. Important Concepts

| Concept | Explanation |
|---|---|
| Multisignature Wallet | A wallet controlled by multiple owners. |
| Owner | An address authorized to manage wallet transactions. |
| Approval | Confirmation from an owner for a proposed payment. |
| 2-of-3 | Two approvals are required from three owners. |
| Approval Count | Number of owners who approved a transaction. |
| Duplicate Approval | A second approval from the same owner for the same transaction is not allowed. |
| Executed Status | Records whether a payment has already been completed. |

## 10. Conclusion

In this assignment, we successfully implemented a 2-of-3 Multisignature Wallet using Solidity.

The wallet was configured with three different owners and required at least two distinct approvals before executing a payment.

We tested that one approval was insufficient, that duplicate approvals were rejected, and that an executed payment could not be executed again.

**Assignment Result:** Successfully demonstrated a Multisignature Wallet with three owners, two required approvals, ETH payment execution, and protection against duplicate approvals and repeated execution.

**Note:** This is an educational demonstration contract. A production multisignature wallet would require additional security features, testing, and an independent security review.