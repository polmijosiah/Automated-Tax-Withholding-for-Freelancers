# 💰 Automated Tax Withholding for Freelancers

> Smart invoices that automatically split payments into tax, savings, and payout buckets — making freelancer compliance simple and deterministic! 🎯

## 🚀 Overview

This Clarity smart contract automates tax withholding for freelancers by intelligently splitting invoice payments into three separate buckets:

- 🏛️ **Tax Withholding**: Automatically set aside taxes based on configured rates
- 💾 **Savings**: Build emergency funds with automated savings allocation  
- 💸 **Net Payout**: Immediate access to your earned income after deductions

## ✨ Features

- 📋 **Smart Invoice Creation**: Generate invoices with automatic tax calculations
- 🔄 **Automated Payment Splitting**: Deterministic splits reduce compliance mistakes
- 👤 **Freelancer Registration**: Configure personalized tax and savings rates
- 💳 **Flexible Withdrawals**: Separate access to tax, savings, and payout funds
- 🛡️ **Secure & Transparent**: All transactions on the Stacks blockchain
- ⚙️ **Platform Fee Management**: Built-in fee structure for platform sustainability

## 🛠️ Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
git clone https://github.com/polmijosiah/Automated-Tax-Withholding-for-Freelancers.git
cd Automated-Tax-Withholding-for-Freelancers
clarinet integrate
```

## 📖 Usage Guide

### 1️⃣ Register as a Freelancer

```clarity
(contract-call? .contract register-freelancer u2500 u1000)
```
- **Tax Rate**: 2500 = 25% (basis points: 10000 = 100%)
- **Savings Rate**: 1000 = 10%

### 2️⃣ Create an Invoice

```clarity
(contract-call? .contract create-invoice 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u1000000)
```
- **Client**: Principal address of the client
- **Amount**: Invoice amount in microSTX

### 3️⃣ Client Pays Invoice

```clarity
(contract-call? .contract pay-invoice u1)
```
- **Invoice ID**: The ID returned from create-invoice

### 4️⃣ Withdraw Funds

```clarity
;; Withdraw payout (immediate income)
(contract-call? .contract withdraw-payout u500000)

;; Withdraw savings
(contract-call? .contract withdraw-savings u100000)

;; Withdraw tax withholding
(contract-call? .contract withdraw-tax u250000)
```

### 5️⃣ Update Your Rates

```clarity
(contract-call? .contract update-rates u3000 u1500)
```

## 🔍 Read-Only Functions

### Check Freelancer Status
```clarity
(contract-call? .contract get-freelancer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### View Invoice Details
```clarity
(contract-call? .contract get-invoice u1)
```

### Platform Information
```clarity
(contract-call? .contract get-platform-fee-rate)
(contract-call? .contract get-contract-balance)
```

## 💡 How It Works

1. **Registration**: Freelancers set their tax rate (e.g., 25%) and savings rate (e.g., 10%)
2. **Invoice Creation**: System calculates splits automatically based on rates
3. **Payment Processing**: When clients pay, funds are automatically distributed:
   - Tax bucket gets 25%
   - Savings bucket gets 10%  
   - Platform fee (2.5% default)
   - Remaining ~62.5% goes to payout bucket
4. **Withdrawal**: Freelancers can withdraw from each bucket independently

## 📊 Rate Configuration

Rates are specified in basis points where **10000 = 100%**:

| Percentage | Basis Points |
|------------|--------------|
| 5%         | 500          |
| 10%        | 1000         |
| 25%        | 2500         |
| 30%        | 3000         |

## 🔒 Security Features

- ✅ Owner-only admin functions
- ✅ Freelancer authorization checks  
- ✅ Balance validation before withdrawals
- ✅ Invoice status tracking
- ✅ Rate limit validation (total rates ≤ 100%)

## 🧪 Testing

```bash
clarinet test
```

Run the test suite to verify contract functionality and edge cases.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes  
4. Push to the branch
5. Create a Pull Request

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🆘 Support

For questions or support, please open an issue on GitHub or reach out to the development team.

---

**Built with ❤️ for the freelancer community on Stacks blockchain** 🌟
