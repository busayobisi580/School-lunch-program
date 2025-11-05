# School Lunch Program

## Overview

The School Lunch Program is a blockchain-based nutrition assistance platform designed to manage student meal eligibility, menu planning, dietary restrictions, and reimbursement tracking. This smart contract solution provides transparent, efficient management of school nutrition programs with comprehensive tracking and compliance features.

## Purpose

This platform addresses critical challenges in school nutrition management by:
- Verifying and tracking student meal eligibility
- Planning nutritious menus that meet federal guidelines
- Managing individual dietary restrictions and allergies
- Processing federal and state reimbursements
- Monitoring nutrition standards compliance
- Tracking meal participation and costs

## Features

### Student Eligibility Management
- Verify eligibility based on family income levels
- Support for free, reduced-price, and full-price categories
- Confidential eligibility status tracking
- Annual recertification workflows
- Integration with federal assistance programs

### Menu Planning
- Create weekly and monthly meal menus
- Track nutritional content and compliance
- Manage recipe databases
- Support for breakfast, lunch, and snack programs
- Seasonal menu variations

### Dietary Restrictions
- Track student allergies and intolerances
- Manage religious dietary requirements
- Support for vegetarian/vegan options
- Medical dietary accommodations
- Parent communication and consent tracking

### Reimbursement Processing
- Calculate federal reimbursement amounts
- Track state supplemental funding
- Generate compliance reports
- Meal count verification
- Audit trail for financial accountability

### Nutrition Standards
- Monitor USDA nutrition requirements
- Track sodium, calorie, and nutrient levels
- Whole grain compliance
- Fresh fruit and vegetable requirements
- Meal pattern adherence

## Smart Contract Architecture

### Core Contract: `meal-program-manager`

The main contract implements:
- **Eligibility Verification**: Manage student meal eligibility status
- **Menu Planning**: Create and manage nutritious meal plans
- **Dietary Tracking**: Record and honor dietary restrictions
- **Reimbursement Processing**: Calculate and track meal reimbursements
- **Nutrition Monitoring**: Ensure compliance with nutrition standards

### Data Structures

- **Students Map**: Stores student eligibility and dietary information
- **Menus Map**: Tracks meal plans and nutritional content
- **Meals Map**: Records daily meal service and participation
- **Reimbursements Map**: Manages funding calculations and disbursements
- **Dietary Restrictions Map**: Maintains allergy and accommodation records

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/busayobisi580/School-lunch-program.git

# Navigate to project directory
cd School-lunch-program

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Open Clarinet console for interactive testing
clarinet console

# Check all contracts
clarinet check
```

## Usage Examples

### Register Student Eligibility

```clarity
(contract-call? .meal-program-manager register-student
  {
    student-id: u12345,
    eligibility-status: "free",
    dietary-restrictions: (list "peanut-allergy" "lactose-intolerant"),
    expiration-date: u1234567890
  }
)
```

### Create Weekly Menu

```clarity
(contract-call? .meal-program-manager create-menu
  {
    week-number: u42,
    meals: (list
      {day: "monday", entree: "Pizza", calories: u450, meets-standards: true}
      {day: "tuesday", entree: "Chicken", calories: u500, meets-standards: true}
    )
  }
)
```

### Process Reimbursement

```clarity
(contract-call? .meal-program-manager calculate-reimbursement
  {
    month: u9,
    free-meals: u1500,
    reduced-meals: u300,
    paid-meals: u800
  }
)
```

## Security Considerations

- Confidential student eligibility information
- Role-based access for administrators and nutrition staff
- Audit trail for all financial transactions
- Compliance with FERPA privacy requirements
- Secure dietary restriction handling

## Testing

The project includes comprehensive test coverage:

```bash
# Run all tests
npm test

# Run specific test file
npm test -- tests/meal-program-manager.test.ts
```

## Deployment

Contracts can be deployed to Stacks blockchain:

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet (requires additional configuration)
clarinet deploy --mainnet
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions, please open an issue on GitHub.

## Compliance

This system is designed to support compliance with:
- USDA National School Lunch Program (NSLP) requirements
- Child Nutrition Reauthorization Act
- Healthy, Hunger-Free Kids Act
- State and local nutrition standards

## Roadmap

- [ ] Mobile app for meal counts and attendance
- [ ] Parent portal for meal payment and menu viewing
- [ ] Real-time inventory management
- [ ] Predictive analytics for meal planning
- [ ] Integration with student information systems

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain, supporting transparent and efficient school nutrition program management.
