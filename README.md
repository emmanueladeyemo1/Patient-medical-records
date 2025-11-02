# Patient Medical Records

A blockchain-based patient-controlled health record system enabling secure sharing with healthcare providers while maintaining privacy and data sovereignty.

## Overview

This smart contract system empowers patients with complete control over their medical records. Using blockchain technology, patients can securely store, manage, and selectively share their health information with authorized healthcare providers while maintaining full privacy and data ownership.

## Features

- **Patient-Controlled Access**: Patients have complete control over who can view their records
- **Secure Storage**: Encrypted medical record references stored on blockchain
- **Provider Sharing**: Granular permission system for healthcare provider access
- **Privacy Compliance**: HIPAA-compliant access controls and audit logging
- **Audit Trail**: Immutable record of all access and modifications
- **Emergency Access**: Special provisions for emergency medical situations
- **Record Versioning**: Track changes and updates to medical records over time
- **Access Expiration**: Time-limited permissions for temporary provider access

## Smart Contracts

### health-record-manager

The core contract managing patient records, provider permissions, and access control.

**Key Functions:**
- Store medical record references securely
- Manage granular access permissions
- Facilitate selective provider sharing
- Ensure privacy compliance
- Maintain comprehensive audit logs
- Handle emergency access protocols
- Track record modifications and versions

## Use Cases

- **Primary Care**: Share records with family doctors and specialists
- **Hospital Visits**: Grant temporary access during treatment
- **Emergency Care**: Emergency access for critical situations
- **Specialist Referrals**: Controlled sharing for consultations
- **Medical Research**: Anonymous data sharing with patient consent
- **Insurance Claims**: Authorized record verification
- **Second Opinions**: Share records with consulting physicians
- **Telemedicine**: Remote provider access management

## Technical Architecture

The system uses Clarity smart contracts providing:
- Patient-centric access control model
- Cryptographic record identification
- Time-based permission expiration
- Role-based provider access
- Emergency override protocols
- Comprehensive audit logging
- Privacy-preserving design

## Privacy & Compliance

- **HIPAA Compliance**: Full compliance with healthcare privacy regulations
- **Data Minimization**: Only record hashes stored on-chain
- **Patient Consent**: Explicit consent required for all access
- **Right to Revoke**: Patients can revoke access at any time
- **Audit Transparency**: Complete access history available
- **Encryption**: All sensitive data encrypted off-chain

## Security Features

- Patient-only permission management
- Provider verification and authentication
- Time-limited access grants
- Emergency access with audit trail
- Tamper-proof access logs
- Record integrity verification
- Revocation capabilities

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/emmanueladeyemo1/Patient-medical-records.git
cd Patient-medical-records

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run contract tests
clarinet test

# Interactive console
clarinet console
```

## Contract Deployment

Contracts are designed for deployment on the Stacks blockchain (mainnet/testnet).

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Benefits

- **Patient Empowerment**: Complete control over personal health data
- **Improved Care**: Easy sharing enables better coordinated care
- **Reduced Costs**: Eliminate duplicate tests and procedures
- **Portability**: Access records from anywhere
- **Security**: Blockchain-based immutable audit trail
- **Privacy**: Patient controls all access decisions

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## Support

For questions or support, please open an issue in the GitHub repository.
