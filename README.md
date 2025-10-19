# ClassActionFund

A multi-signature wallet smart contract for class action settlements requiring attorney and plaintiff approval for fund disbursements. Built on the Stacks blockchain using Clarity.

## Overview

ClassActionFund provides a secure, transparent mechanism for managing class action settlement funds. The contract implements a dual-signature approval system where both the designated attorney and plaintiff representative must approve fund disbursement proposals before execution. This ensures accountability and protects the interests of all parties involved in the settlement.

## Features

- **Multi-Signature Authorization**: Requires approval from both attorney and plaintiff before funds can be disbursed
- **Proposal System**: Create detailed disbursement proposals with recipient, amount, and description
- **Approval Tracking**: Track individual approvals from authorized parties
- **Revocable Approvals**: Allow attorneys and plaintiffs to revoke their approval before execution
- **Fund Deposit**: Accept STX token deposits to the contract
- **Balance Inquiry**: Query the current contract balance
- **Role Management**: Contract owner can designate attorney and plaintiff representatives
- **Proposal History**: Maintain a complete record of all proposals and their status
- **Execution Protection**: Prevent double-execution and unauthorized access

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Token**: STX (Stacks native token)
- **Contract Type**: Multi-signature wallet

### Contract Architecture

The contract uses the following data structures:

- **Data Variables**:
  - `proposal-counter`: Tracks the total number of proposals
  - `attorney`: Principal address of the designated attorney
  - `plaintiff`: Principal address of the designated plaintiff representative

- **Data Maps**:
  - `proposals`: Stores proposal details including recipient, amount, description, approval status, and execution status
  - `approval-records`: Tracks individual approvals for each proposal

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ClassActionFund
```

2. Install dependencies:
```bash
cd ClassActionFund_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Depositing Funds

```clarity
;; Deposit 1000 STX to the contract
(contract-call? .ClassActionFund deposit u1000000000)
```

### Setting Attorney and Plaintiff

```clarity
;; Set the attorney (contract owner only)
(contract-call? .ClassActionFund set-attorney 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Set the plaintiff representative (contract owner only)
(contract-call? .ClassActionFund set-plaintiff 'SP3FGQ8Z7JY9BWYZ5WM53E0M9NK7WHJF0691NZ159)
```

### Creating a Proposal

```clarity
;; Create a disbursement proposal
(contract-call? .ClassActionFund create-proposal
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; recipient
  u500000000                                    ;; amount (500 STX)
  "Settlement payment to claimant #1")          ;; description
```

### Approving a Proposal

```clarity
;; Attorney approves proposal #1
(contract-call? .ClassActionFund approve-proposal u1)

;; Plaintiff approves proposal #1
(contract-call? .ClassActionFund approve-proposal u1)
```

### Executing a Proposal

```clarity
;; Execute proposal #1 (requires both approvals)
(contract-call? .ClassActionFund execute-proposal u1)
```

### Revoking Approval

```clarity
;; Revoke approval for proposal #1 (before execution)
(contract-call? .ClassActionFund revoke-approval u1)
```

### Querying Contract State

```clarity
;; Get contract balance
(contract-call? .ClassActionFund get-balance)

;; Get proposal details
(contract-call? .ClassActionFund get-proposal u1)

;; Check if address has approved a proposal
(contract-call? .ClassActionFund has-approved u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get total proposal count
(contract-call? .ClassActionFund get-proposal-count)

;; Check attorney address
(contract-call? .ClassActionFund get-attorney)

;; Check plaintiff address
(contract-call? .ClassActionFund get-plaintiff)

;; Verify if address is attorney
(contract-call? .ClassActionFund is-attorney 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Verify if address is plaintiff
(contract-call? .ClassActionFund is-plaintiff 'SP3FGQ8Z7JY9BWYZ5WM53E0M9NK7WHJF0691NZ159)
```

## Contract Functions Documentation

### Read-Only Functions

#### `get-attorney`
Returns the principal address of the designated attorney.

**Returns**: `principal`

#### `get-plaintiff`
Returns the principal address of the designated plaintiff representative.

**Returns**: `principal`

#### `get-proposal (proposal-id uint)`
Retrieves the details of a specific proposal.

**Parameters**:
- `proposal-id`: The ID of the proposal to retrieve

**Returns**: `(optional proposal-data)` containing recipient, amount, description, approval status, execution status, and creation block height

#### `get-balance`
Returns the current STX balance held by the contract.

**Returns**: `uint`

#### `has-approved (proposal-id uint) (approver principal)`
Checks if a specific address has approved a proposal.

**Parameters**:
- `proposal-id`: The ID of the proposal
- `approver`: The principal address to check

**Returns**: `bool`

#### `get-proposal-count`
Returns the total number of proposals created.

**Returns**: `uint`

#### `is-attorney (address principal)`
Checks if the provided address is the designated attorney.

**Parameters**:
- `address`: The principal address to verify

**Returns**: `bool`

#### `is-plaintiff (address principal)`
Checks if the provided address is the designated plaintiff.

**Parameters**:
- `address`: The principal address to verify

**Returns**: `bool`

### Public Functions

#### `set-attorney (new-attorney principal)`
Sets the designated attorney address. Only callable by the contract owner.

**Parameters**:
- `new-attorney`: The principal address of the new attorney

**Returns**: `(response bool uint)`

**Errors**:
- `err-owner-only (u100)`: Caller is not the contract owner

#### `set-plaintiff (new-plaintiff principal)`
Sets the designated plaintiff representative address. Only callable by the contract owner.

**Parameters**:
- `new-plaintiff`: The principal address of the new plaintiff representative

**Returns**: `(response bool uint)`

**Errors**:
- `err-owner-only (u100)`: Caller is not the contract owner

#### `deposit (amount uint)`
Deposits STX tokens into the contract. Callable by anyone.

**Parameters**:
- `amount`: The amount of STX to deposit (in microSTX)

**Returns**: `(response bool uint)`

**Errors**:
- `err-invalid-amount (u106)`: Amount is zero or invalid

#### `create-proposal (recipient principal) (amount uint) (description (string-ascii 256))`
Creates a new disbursement proposal. Only callable by the attorney or plaintiff.

**Parameters**:
- `recipient`: The principal address to receive the funds
- `amount`: The amount of STX to disburse (in microSTX)
- `description`: A description of the proposal (max 256 characters)

**Returns**: `(response uint uint)` - The proposal ID on success

**Errors**:
- `err-not-authorized (u101)`: Caller is neither attorney nor plaintiff
- `err-invalid-amount (u106)`: Amount is zero or invalid

#### `approve-proposal (proposal-id uint)`
Approves a proposal. Only callable by the attorney or plaintiff. Each party can only approve once.

**Parameters**:
- `proposal-id`: The ID of the proposal to approve

**Returns**: `(response bool uint)`

**Errors**:
- `err-not-authorized (u101)`: Caller is neither attorney nor plaintiff
- `err-proposal-not-found (u103)`: Proposal does not exist
- `err-proposal-already-executed (u104)`: Proposal has already been executed
- `err-already-approved (u102)`: Caller has already approved this proposal

#### `execute-proposal (proposal-id uint)`
Executes a proposal that has been approved by both attorney and plaintiff. Transfers the specified amount to the recipient.

**Parameters**:
- `proposal-id`: The ID of the proposal to execute

**Returns**: `(response bool uint)`

**Errors**:
- `err-not-authorized (u101)`: Caller is neither attorney nor plaintiff
- `err-proposal-not-found (u103)`: Proposal does not exist
- `err-proposal-already-executed (u104)`: Proposal has already been executed
- `err-insufficient-approvals (u105)`: Both attorney and plaintiff have not approved

#### `revoke-approval (proposal-id uint)`
Revokes a previously granted approval. Only callable before proposal execution.

**Parameters**:
- `proposal-id`: The ID of the proposal

**Returns**: `(response bool uint)`

**Errors**:
- `err-not-authorized (u101)`: Caller has not approved this proposal or is not authorized
- `err-proposal-not-found (u103)`: Proposal does not exist
- `err-proposal-already-executed (u104)`: Proposal has already been executed

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action can only be performed by contract owner |
| u101 | err-not-authorized | Caller is not authorized to perform this action |
| u102 | err-already-approved | Caller has already approved this proposal |
| u103 | err-proposal-not-found | Proposal ID does not exist |
| u104 | err-proposal-already-executed | Proposal has already been executed |
| u105 | err-insufficient-approvals | Both attorney and plaintiff approval required |
| u106 | err-invalid-amount | Amount must be greater than zero |
| u107 | err-transfer-failed | STX transfer failed |
| u108 | err-attorney-exists | Attorney already set |
| u109 | err-plaintiff-exists | Plaintiff already set |
| u110 | err-not-attorney | Caller is not the designated attorney |
| u111 | err-not-plaintiff | Caller is not the designated plaintiff |

## Deployment Guide

### Using Clarinet

1. Configure your deployment settings in `Clarinet.toml`:

```toml
[contracts.ClassActionFund]
path = "contracts/ClassActionFund.clar"
```

2. Deploy to testnet:

```bash
clarinet integrate
```

3. Deploy to mainnet:

```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Post-Deployment Setup

After deploying the contract, the contract owner should:

1. Set the attorney address:
```clarity
(contract-call? .ClassActionFund set-attorney <attorney-principal>)
```

2. Set the plaintiff representative address:
```clarity
(contract-call? .ClassActionFund set-plaintiff <plaintiff-principal>)
```

3. Deposit initial settlement funds:
```clarity
(contract-call? .ClassActionFund deposit <amount>)
```

## Security Notes

### Best Practices

- **Role Assignment**: The contract owner should set the attorney and plaintiff addresses immediately after deployment
- **Proposal Review**: Both attorney and plaintiff should thoroughly review all proposal details before approval
- **Approval Revocation**: Approvals can be revoked before execution if errors are discovered
- **Amount Validation**: All amounts are validated to be greater than zero
- **Double-Execution Protection**: Proposals cannot be executed more than once
- **Authorization Checks**: All sensitive functions verify caller authorization

### Security Considerations

1. **Contract Owner Privileges**: The contract owner has exclusive rights to set attorney and plaintiff addresses. This address should be secured with strong key management practices.

2. **Multi-Signature Requirement**: Both attorney and plaintiff must approve proposals. This prevents unilateral fund disbursement.

3. **Immutable Execution**: Once executed, proposals cannot be reversed. Ensure all details are correct before approval.

4. **Balance Verification**: Check contract balance before creating proposals to ensure sufficient funds are available.

5. **Approval Tracking**: The contract maintains separate approval records to prevent approval bypass attacks.

6. **Block Height Timestamp**: Proposals record the block height at creation for audit purposes.

### Audit Recommendations

- Conduct thorough testing in a testnet environment before mainnet deployment
- Review all proposal details multiple times before approval
- Implement off-chain monitoring for proposal creation and execution events
- Maintain detailed records of all transactions for legal compliance
- Consider implementing time-locks or additional approval requirements for large disbursements
- Regular security audits by qualified smart contract auditors are recommended

## Development

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Run tests in watch mode
npm run test:watch
```

### Project Structure

```
ClassActionFund/
├── ClassActionFund_contract/
│   ├── contracts/
│   │   └── ClassActionFund.clar
│   ├── tests/
│   ├── .vscode/
│   │   ├── settings.json
│   │   └── tasks.json
│   ├── package.json
│   └── tsconfig.json
└── README.md
```

## License

ISC

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

## Support

For questions or issues, please open an issue in the project repository.
