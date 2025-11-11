# Small Business Merchant Cash Advance Platform

A blockchain-based alternative financing platform providing working capital to small businesses based on future credit card receivables with automated daily repayment processing.

## Overview

The Small Business Merchant Cash Advance Platform is a decentralized lending solution that assesses credit card processing volumes and provides immediate working capital advances. Repayments are automatically collected as a percentage of daily credit card sales, offering flexible financing that adjusts with business performance.

## Key Features

### Credit Card Volume Assessment
- Historical credit card transaction analysis
- Average daily sales calculation
- Peak season and trend identification
- Revenue volatility assessment
- Processing volume verification
- Multi-month performance review

### Working Capital Advances
- Rapid funding approval process
- Advance amount based on receivables
- Factor rate pricing model
- No fixed monthly payments
- Flexible repayment tied to sales
- Same-day funding availability

### Daily Repayment Collection
- Automated holdback percentage
- Real-time sales tracking
- Daily settlement processing
- Proportional repayment model
- No payment during slow periods
- Accelerated payoff capability

### Receivables Tracking
- Outstanding balance monitoring
- Repayment progress tracking
- Future receivables projection
- Payment history logging
- Settlement reconciliation
- Balance updates in real-time

### Merchant Account Management
- Business profile maintenance
- Credit card processor integration
- Multi-location support
- Account status monitoring
- Performance analytics
- Risk assessment scoring

## System Architecture

Built on the Stacks blockchain with Clarity smart contracts, ensuring:
- **Transparency**: Clear terms and repayment tracking
- **Automation**: Daily collection without manual intervention
- **Immutability**: Tamper-proof transaction records
- **Accessibility**: Fast funding for underserved businesses
- **Flexibility**: Repayments scale with business performance

## Smart Contracts

### merchant-advance-manager
Core contract functionality:
- Advance application and approval
- Credit card volume verification
- Daily repayment processing
- Receivables balance tracking
- Merchant account management
- Payment reconciliation

## Use Cases

### For Small Business Owners
- Access working capital quickly
- No collateral requirements
- Repayments match cash flow
- Maintain ownership equity
- Bridge seasonal cash gaps
- Fund inventory or expansion

### For Alternative Lenders
- Automate underwriting process
- Reduce default risk
- Scale lending operations
- Track performance metrics
- Manage merchant portfolio
- Process payments efficiently

### For Payment Processors
- Offer value-added services
- Generate additional revenue
- Strengthen merchant relationships
- Facilitate capital access
- Integrate lending products
- Support merchant growth

### For Investors
- Invest in merchant receivables
- Diversify portfolios
- Access transparent performance data
- Receive automated distributions
- Monitor risk exposure
- Track portfolio metrics

## Benefits

- **Speed**: Funding in 24-48 hours vs. weeks for traditional loans
- **Flexibility**: Repayments adjust automatically with sales volume
- **Accessibility**: Serves businesses unable to qualify for bank loans
- **Simplicity**: Minimal documentation required
- **No Fixed Debt**: Not recorded as traditional debt obligation
- **Growth Friendly**: Doesn't restrict future borrowing capacity
- **Performance-Based**: Bad months mean lower payments

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet configured
- Understanding of merchant cash advance mechanics
- Basic Clarity smart contract knowledge

### Installation

```bash
# Clone the repository
git clone https://github.com/mojeedutman/Small-business-merchant-cash-advance.git

# Navigate to project directory
cd Small-business-merchant-cash-advance

# Install dependencies
npm install

# Run Clarinet checks
clarinet check
```

### Testing

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check
```

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Network**: Mainnet / Testnet

## Merchant Eligibility

Typical requirements for participating merchants:
- Minimum 6 months in business
- Minimum monthly credit card volume ($5,000-$10,000)
- Processing through supported gateways
- Active merchant account
- Consistent sales history
- No outstanding bankruptcies

## Advance Terms

Standard financing parameters:
- **Advance Amount**: $5,000 - $500,000
- **Factor Rate**: 1.10 - 1.40 (10% - 40% fee)
- **Holdback Rate**: 10% - 20% of daily sales
- **Repayment Period**: Typically 3-12 months
- **No Prepayment Penalties**: Pay off early without fees
- **Daily Remittance**: Automatic ACH or processor holdback

## Risk Management

Platform includes:
- Credit score verification
- Bank statement analysis
- Time-in-business requirements
- Industry risk assessment
- Volume verification
- Fraud detection mechanisms

## Regulatory Compliance

Designed to support compliance with:
- State lending regulations
- Truth in Lending Act (TILA) disclosures
- Fair Credit Reporting Act (FCRA)
- Fair Debt Collection Practices Act (FDCPA)
- State usury law considerations
- Consumer Financial Protection Bureau (CFPB) guidelines

## Integration Partners

Compatible with major payment processors:
- Square
- Stripe
- PayPal
- Clover
- Toast
- Shopify Payments

## Future Enhancements

- AI-powered underwriting
- Real-time approval decisions
- Multiple advance products
- Merchant loyalty rewards
- Seasonal advance adjustments
- International market support
- Revenue-based financing options

## Contributing

Contributions from fintech developers, lending professionals, and blockchain specialists are welcome. Please review our contributing guidelines before submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or feature requests, please open an issue on GitHub or contact our development team.

## Acknowledgments

Built with Clarinet and the Stacks blockchain to democratize small business access to working capital financing.

## Disclaimer

This platform facilitates merchant cash advance agreements. All parties should understand that merchant cash advances are purchases of future receivables, not loans. Terms vary based on business performance and risk assessment. Merchants should carefully review all terms before accepting an advance.
