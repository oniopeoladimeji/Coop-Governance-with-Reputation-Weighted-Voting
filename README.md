# 🏛️ Coop Governance with Reputation-Weighted Voting

A decentralized cooperative governance system built on Stacks blockchain where voting power reflects member participation history and reputation.

## 🌟 Features

- 👥 **Member Management**: Join the cooperative and build your reputation
- 🎯 **Reputation System**: Earn points through active participation
- 📝 **Proposal Creation**: Submit governance proposals (requires minimum reputation)
- 🗳️ **Weighted Voting**: Vote with power proportional to your reputation and participation
- ⚡ **Automatic Execution**: Proposals execute automatically when approved
- 🏆 **Participation Rewards**: Bonus reputation for long-term engagement

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for interactions

### Installation
```bash
git clone <repository-url>
cd Coop-Governance-with-Reputation-Weighted-Voting
clarinet console
```

## 📖 Usage

### 1. 🔐 Join the Cooperative
```clarity
(contract-call? .Coop-Governance-with-Reputation-Weighted-Voting join-coop)
```
- Grants 50 initial reputation points
- Records join timestamp for participation bonuses

### 2. 💡 Create a Proposal
```clarity
(contract-call? .Coop-Governance-with-Reputation-Weighted-Voting 
  create-proposal 
  "Proposal Title" 
  "Detailed description of the proposal")
```
- Requires minimum 10 reputation points
- Adds 10 reputation points to creator
- Sets 144-block voting period

### 3. 🗳️ Vote on Proposals
```clarity
(contract-call? .Coop-Governance-with-Reputation-Weighted-Voting 
  vote 
  u1 ; proposal ID
  true) ; true for yes, false for no
```
- Voting power = base reputation + participation bonus
- Adds 3 reputation points per vote
- One vote per member per proposal

### 4. ⚖️ Execute Approved Proposals
```clarity
(contract-call? .Coop-Governance-with-Reputation-Weighted-Voting 
  execute-proposal 
  u1) ; proposal ID
```
- Available after voting period ends
- Requires more yes votes than no votes

## 🔍 Read Functions

### Check Member Information
```clarity
(contract-call? .Coop-Governance-with-Reputation-Weighted-Voting 
  get-member-info 
  'SP1234567890ABCDEF)
```

### View Proposal Details
```clarity
(contract-call? .Coop-Governance-with-Reputation-Weighted-Voting 
  get-proposal-info 
  u1)
```

### Calculate Voting Power
```clarity
(contract-call? .Coop-Governance-with-Reputation-Weighted-Voting 
  calculate-voting-power 
  'SP1234567890ABCDEF)
```

## 💎 Reputation System

### Base Reputation Sources
- 🎉 **Joining**: 50 points initially
- 📋 **Creating Proposals**: +10 points each
- 🗳️ **Casting Votes**: +3 points each

### Participation Bonuses
- 📝 **Proposal Creation**: +5 points per proposal
- 🗳️ **Vote Participation**: +2 points per vote  
- 🕐 **Longevity**: +20 points after 1000 blocks membership

## 📊 Contract Constants

- **Minimum Reputation**: 10 points (to create proposals)
- **Voting Period**: 144 blocks (~24 hours)
- **Initial Reputation**: 50 points for new members

## 🛠️ Testing

Run the test suite:
```bash
clarinet test
```

## 📄 Contract Functions

### Public Functions
- `join-coop()` - Join the cooperative
- `create-proposal(title, description)` - Submit new proposal
- `vote(proposal-id, support)` - Cast weighted vote
- `execute-proposal(proposal-id)` - Execute approved proposal
- `update-reputation(member, points)` - Update member reputation

### Read-Only Functions
- `get-member-info(address)` - Member details
- `get-proposal-info(proposal-id)` - Proposal information
- `get-vote-info(proposal-id, voter)` - Vote details
- `get-proposal-count()` - Total proposals created
- `calculate-voting-power(address)` - Member's voting weight

## 🔐 Error Codes

- `u100` - Not a member
- `u101` - Already a member  
- `u102` - Not authorized
- `u103` - Invalid proposal
- `u104` - Already voted
- `u105` - Voting period closed
- `u106` - Proposal not found
- `u107` - Insufficient reputation

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📜 License

MIT License - see LICENSE file for details
