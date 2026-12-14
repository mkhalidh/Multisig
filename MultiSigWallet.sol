// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MultiSigWallet {
    address[3] public owners;

    uint256 public constant REQUIRED_APPROVALS = 2;

    struct Transaction {
        address to;
        uint256 value;
        uint256 approvalCount;
        bool executed;
    }

    Transaction[] public transactions;

    mapping(uint256 => mapping(address => bool)) public approved;

    modifier onlyOwner() {
        require(isOwner(msg.sender), "Not an owner");
        _;
    }

    constructor(
        address owner1,
        address owner2,
        address owner3
    ) {
        require(
            owner1 != address(0) &&
            owner2 != address(0) &&
            owner3 != address(0),
            "Invalid owner address"
        );

        require(
            owner1 != owner2 &&
            owner1 != owner3 &&
            owner2 != owner3,
            "Owners must be different"
        );

        owners[0] = owner1;
        owners[1] = owner2;
        owners[2] = owner3;
    }

    function isOwner(address account) public view returns (bool) {
        return (
            account == owners[0] ||
            account == owners[1] ||
            account == owners[2]
        );
    }

    // Anyone who is an owner can create a payment proposal.
    function submitTransaction(
        address to,
        uint256 value
    ) external onlyOwner {
        require(to != address(0), "Invalid recipient");

        transactions.push(
            Transaction({
                to: to,
                value: value,
                approvalCount: 0,
                executed: false
            })
        );
    }

    // Each owner can approve a transaction only once.
    function confirmTransaction(
        uint256 txId
    ) external onlyOwner {
        require(txId < transactions.length, "Transaction does not exist");
        require(!transactions[txId].executed, "Already executed");
        require(!approved[txId][msg.sender], "Already approved");

        approved[txId][msg.sender] = true;
        transactions[txId].approvalCount++;
    }

    // Requires two different owners' approvals.
    function executeTransaction(
        uint256 txId
    ) external onlyOwner {
        require(txId < transactions.length, "Transaction does not exist");

        Transaction storage transaction = transactions[txId];

        require(!transaction.executed, "Already executed");
        require(
            transaction.approvalCount >= REQUIRED_APPROVALS,
            "Not enough approvals"
        );
        require(
            address(this).balance >= transaction.value,
            "Insufficient wallet balance"
        );

        // Mark executed before transferring funds.
        transaction.executed = true;

        (bool success, ) = payable(transaction.to).call{
            value: transaction.value
        }("");

        require(success, "Payment failed");
    }

    // Allows the wallet to receive ETH.
    receive() external payable {}

    function getTransactionCount() external view returns (uint256) {
        return transactions.length;
    }
}