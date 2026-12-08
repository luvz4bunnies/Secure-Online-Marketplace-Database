# Secure-Online-Marketplace-Database

## Overview

This project implements a secure online marketplace database using PostgreSQL. The system supports buyers, sellers, support staff, administrators, and auditors while enforcing strong security controls through role-based access control (RBAC), row-level security (RLS), monitoring, auditing, and recovery procedures. The database was designed to protect marketplace data, support least-privilege access, maintain transaction integrity, and provide evidence of security monitoring and recovery operations.

---

## Project Features

### Marketplace Functionality
- User registration and profile management
- Category-based marketplace listings
- Order and order item processing
- Buyer-to-seller messaging
- Product reviews
- Customer support case management
- Payment token tracking using synthetic references

### Security Controls
- Role-based access control (RBAC)
- Principle of least privilege
- Group roles and login roles
- Ownership separation
- Row-Level Security (RLS)
- FORCE ROW LEVEL SECURITY enforcement
- Permission auditing
- Support case reviewer controls

### Secure Database Programming
- Parameterized query examples
- Allowlisted sorting function
- Secure error handling
- Review validation trigger
- Transaction consistency demonstrations

### Monitoring and Auditing
- Login monitoring
- Failed authentication tracking
- Policy change monitoring
- Administrative action auditing
- Support case access monitoring
- Approved reviewer activity monitoring
- Audit evidence queries

### Backup and Recovery
- Backup event tracking
- Backup verification evidence
- Recovery verification queries
- Security configuration recovery validation

---

## Database Structure

### Core Tables

| Table | Purpose |
|---------|---------|
| users | Stores user accounts and roles |
| profiles | Stores user profile information |
| categories | Stores marketplace categories |
| listings | Stores products for sale |
| orders | Stores customer purchases |
| order_items | Stores individual items within orders |
| payment_tokens | Stores synthetic payment references |
| messages | Stores buyer-seller communications |
| reviews | Stores purchase-based reviews |
| support_cases | Stores disputes and support requests |
| account_actions | Stores administrative activity |
| audit_events | Stores security and audit logs |

---

## Security Architecture

### Roles

- marketplace_buyer
- marketplace_seller
- marketplace_support
- marketplace_admin
- marketplace_auditor
- marketplace_owner
- marketplace_app

### Login Accounts

- marketplace_app_login
- marketplace_admin_login
- marketplace_auditor_login

### Row-Level Security

RLS policies ensure that users may only access records they are authorized to view.

Examples include:

- Buyers can only view their own orders.
- Sellers can only manage their own listings.
- Message participants can only view their own conversations.
- Support cases are restricted to reporting users, assigned staff, and approved reviewers.
- Sellers can only view fulfillment information related to their own products.

---

## Security Features Implemented

### Authentication and Authorization
- Role-based permissions
- Restricted schema access
- Default privilege management
- PUBLIC privilege revocation

### Data Protection
- Password hash storage
- Synthetic payment references
- SSL verification checks
- Least-privilege access controls

### Integrity Controls
- Foreign key validation
- CHECK constraints
- Trigger-based review verification
- Transaction management
- Order total validation

### Monitoring Controls
- Audit event logging
- Administrative action tracking
- Login monitoring
- Policy change monitoring
- Support case monitoring
- Backup monitoring

---

## Backup and Recovery

The project includes:

- Backup event documentation
- Backup verification records
- Recovery testing evidence
- Database integrity verification queries
- Security-configuration recovery validation

Recovery verification confirms that:

- Business data remains available
- Security roles are restored
- Audit records remain intact
- Backup and restore activities are documented

---

## Technologies Used

- PostgreSQL
- SQL
- PL/pgSQL
- Row-Level Security (RLS)
- Role-Based Access Control (RBAC)

---

## Repository Contents

- Section A – Database Schema Design
- Section B – Roles and Ownership
- Section C – Permissions and Least Privilege
- Section D – Row-Level Security Policies
- Section E – Secure Coding Controls
- Section F – Data Protection Controls
- Section G – Monitoring and Auditing
- Section H – Backup and Recovery

---

## Author

SCIA 340 Final Project

Secure Online Marketplace Database
