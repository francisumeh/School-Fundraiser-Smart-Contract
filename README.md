# School Fundraiser Smart Contract

A comprehensive Clarity smart contract for managing school fundraising campaigns on the Stacks blockchain.

## Overview

This smart contract enables schools to create and manage transparent fundraising campaigns with full donation tracking, goal monitoring, and secure fund withdrawal mechanisms.

## Features

- **Campaign Management**: Initialize campaigns with custom goals and names
- **Donation Processing**: Accept STX donations with automatic balance tracking
- **Progress Monitoring**: Real-time goal progress and percentage calculations
- **Donor History**: Complete transaction history for each contributor (up to 50 donations)
- **Secure Withdrawals**: Admin-only fund withdrawal after goal achievement
- **Access Control**: Role-based permissions with admin transfer capability

## Key Functions

### Public Functions

#### `initialize-campaign`
```clarity
(initialize-campaign (goal uint) (name (string-ascii 100)))
```
Starts a new fundraising campaign. Admin only.

#### `donate`
```clarity
(donate (amount uint))
```
Make a donation to the active campaign. Automatically tracks contribution history.

#### `enable-withdrawal`
```clarity
(enable-withdrawal)
```
Activates withdrawal phase once goal is reached. Admin only.

#### `withdraw-funds`
```clarity
(withdraw-funds (amount uint))
```
Withdraw raised funds to admin address. Requires withdrawal to be enabled. One-time operation.

#### `end-campaign`
```clarity
(end-campaign)
```
Manually end the campaign. Admin only.

#### `transfer-admin`
```clarity
(transfer-admin (new-admin principal))
```
Transfer administrative rights to a new address.

### Read-Only Functions

- `get-donor-amount`: Check total contribution from a specific donor
- `get-campaign-progress`: View detailed campaign metrics
- `is-goal-reached`: Check if fundraising goal has been met
- `get-donor-history`: Retrieve donation history for a donor
- `get-contract-balance`: View current contract STX balance
- `get-campaign-details`: Get complete campaign information

## Usage Flow

1. **Setup**: Admin initializes campaign with goal and name
2. **Fundraising**: Donors contribute STX to the campaign
3. **Monitoring**: Track progress using read-only functions
4. **Completion**: Once goal is reached, admin enables withdrawals
5. **Distribution**: Admin withdraws funds for school use

## Security Features

- Authorization checks on all admin functions
- Amount validation on donations and withdrawals
- Campaign state management (active/inactive)
- One-time withdrawal enforcement
- Goal-reached verification before withdrawal

## Error Codes

- `u401`: Unauthorized access
- `u400`: Invalid amount
- `u402`: Goal already reached
- `u403`: Insufficient funds
- `u404`: Campaign inactive
- `u405`: Already withdrawn

## Limitations

- Maximum 50 donation entries per donor in history
- Campaign names limited to 100 ASCII characters
- Single withdrawal operation per campaign
- Admin must manually enable withdrawal phase

## Example

```clarity
;; Initialize campaign for $10,000 STX
(initialize-campaign u10000000000 "New Playground Fund")

;; Donate 100 STX
(donate u100000000)

;; Check progress
(get-campaign-progress)

;; After goal reached, enable and withdraw
(enable-withdrawal)
(withdraw-funds u10000000000)
```
