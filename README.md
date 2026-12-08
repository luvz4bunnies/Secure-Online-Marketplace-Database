# Secure Online Marketplace Database
### SCIA 340 Final Project

## Project Overview

This project implements a secure online marketplace database using PostgreSQL. The system supports buyers, sellers, support staff, administrators, auditors, and application services while enforcing security through role-based access control (RBAC), row-level security (RLS), auditing, monitoring, backup, and recovery controls.

The database was designed according to security-first principles, ensuring users can only access information necessary for their responsibilities while maintaining accountability, integrity, and recoverability.

---

## Project Objectives

The primary goals of this project are to:

- Design a realistic online marketplace database.
- Implement principle of least privilege access controls.
- Protect sensitive information using row-level security.
- Demonstrate secure database programming practices.
- Monitor security-relevant activity through auditing.
- Implement backup and recovery verification procedures.
- Provide evidence that security controls operate as intended.

---

# Repository Structure

```text
Secure-Online-Marketplace-Database
│
├── Source Code
│   ├── SCIA SQL Statements.sql
│   └── project-source-code
│
├── Documentation
│   ├── Project Report.pdf
│
├── Presentation
│   └── Project Presentation.pptx
│
├── tests
│   ├── Authorized Tests
│   ├── Denied Tests
│
└── README.md
```

---

# Database Features

## Marketplace Functionality

The database supports:

- User account registration
- User profiles
- Product categories
- Marketplace listings
- Order processing
- Order item management
- Payment tracking through synthetic references
- Buyer-seller messaging
- Product reviews
- Customer support cases

---

## Security Features

### Role-Based Access Control (RBAC)

Database roles separate permissions according to business responsibilities:

- Buyer
- Seller
- Support Staff
- Administrator
- Auditor
- Application Service
- Database Owner

Separate login accounts inherit permissions through group roles, supporting centralized privilege management.

---

### Principle of Least Privilege

Permissions are granted only when required.

Examples include:

- Buyers can create orders but cannot modify listings.
- Sellers can manage only their own listings.
- Support staff can access assigned cases.
- Auditors can review audit records.
- Application accounts do not possess administrative privileges.

---

### Row-Level Security (RLS)

Row-Level Security protects sensitive information by restricting access to authorized records.

Implemented protections include:

- Buyers can only view their own orders.
- Sellers can only update their own listings.
- Message participants can only view their own conversations.
- Support cases are restricted to reporting users, assigned staff, and approved reviewers.
- Sellers can only view fulfillment information related to their own products.

FORCE ROW LEVEL SECURITY is enabled to ensure table owners cannot bypass policy enforcement.

---

### Secure Database Programming

The project demonstrates secure coding practices through:

- Parameterized query examples
- Input allowlisting
- Error handling controls
- Review authorization validation
- Transaction management

A trigger verifies that reviews can only be submitted after a completed purchase.

---

## Monitoring and Auditing

Security-relevant activity is recorded through audit logging.

Examples include:

- Login successes
- Login failures
- Listing modifications
- Order access events
- Support case access
- Reviewer activity
- Administrative changes
- Policy modifications
- Backup operations
- Recovery operations

Audit queries provide security evidence for monitoring and compliance reviews.

---

## Data Protection

Sensitive information is protected through:

- Password hash storage
- Security role separation
- Restricted database permissions
- Synthetic payment references
- SSL connection verification
- Privilege audits

The database intentionally avoids storing payment card information.

---

## Backup and Recovery

Recovery controls demonstrate the ability to restore system functionality while preserving security controls.

Recovery validation includes:

- Backup creation evidence
- Backup verification evidence
- Restore verification evidence
- Data integrity validation
- Role restoration verification
- Audit log preservation verification

---

# Database Tables

| Table | Purpose |
|---------|---------|
| users | User accounts |
| profiles | User profile information |
| categories | Product categories |
| listings | Marketplace listings |
| orders | Customer orders |
| order_items | Products within orders |
| payment_tokens | Payment references |
| messages | Buyer-seller communications |
| reviews | Purchase-based reviews |
| support_cases | Customer support and disputes |
| account_actions | Administrative activity |
| audit_events | Security monitoring and audit logging |

---

# Security Controls Implemented

## Authentication and Authorization

- Role-based permissions
- Login role separation
- Permission inheritance
- Ownership controls
- Default privilege management

## Confidentiality

- Row-Level Security
- Least-privilege permissions
- Restricted support case access
- Protected message visibility

## Integrity

- Constraints
- Foreign keys
- Validation triggers
- Transaction controls
- Review authorization verification

## Accountability

- Audit logs
- Administrative action tracking
- Policy-change monitoring
- Reviewer access monitoring

## Availability

- Backup procedures
- Recovery validation
- Recovery evidence
- Operational verification queries

---

# Testing

The project includes testing for both authorized and unauthorized access.

Testing demonstrates:

- Authorized user actions succeed.
- Unauthorized user actions are denied.
- Row-Level Security functions correctly.
- Role permissions operate as intended.
- Monitoring controls record activity.
- Recovery procedures preserve security controls.

---

# Technologies Used

- PostgreSQL
- SQL
- PL/pgSQL
- Role-Based Access Control (RBAC)
- Row-Level Security (RLS)

---

# Learning Outcomes

This project demonstrates practical experience with:

- Secure database design
- PostgreSQL security architecture
- Role management
- Privilege management
- Row-Level Security policies
- Monitoring and auditing
- Backup and recovery planning
- Database security testing

---

# Author

Vyktorya

SCIA 340 - Database Security Final Project

Secure Online Marketplace Database
