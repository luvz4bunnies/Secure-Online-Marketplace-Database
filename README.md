# Secure Online Marketplace Database
## SCIA 340 Final Project

### Authors
Vyk Jackson, Cosima Carey, Sj Mattheiss

---

# Project Overview

This project implements a secure online marketplace database using PostgreSQL on the Neon cloud database platform. The system supports buyers, sellers, support staff, administrators, auditors, and application services while enforcing security through role-based access control (RBAC), row-level security (RLS), auditing, monitoring, and recovery procedures. The project demonstrates secure database design principles, including least-privilege authorization, transaction integrity, auditing, monitoring, backup verification, and recovery validation.

---

# Repository Structure

```text
Secure-Online-Marketplace-Database
│
├── .env.example
├── .gitignore
│
├── Source Code
│   └── SCIA SQL Statements.sql
│
├── Seed-data
│   └── seed_data.sql
│
├── Project-Report
│   └── SCIA Final Project Report.pdf
│
├── Presentation
│   └── Project Presentation.pptx
│
├── Tests
│   ├── README.md
│   ├── allowed_ests.sql
│   ├── denied_tests.sql
│   └── expected-Results.pdf
│
└── README.md
```

---

# Architecture

The system follows a relational database architecture centered around marketplace operations and security controls.

## Core Marketplace Tables

- users
- profiles
- categories
- listings
- orders
- order_items
- payment_tokens
- messages
- reviews
- support_cases

## Security and Monitoring Tables

- account_actions
- audit_events

## Security Architecture

The database implements:

- Role-Based Access Control (RBAC)
- Principle of Least Privilege
- Row-Level Security (RLS)
- FORCE RLS enforcement
- Permission auditing
- Administrative accountability
- Backup and recovery validation

## Role Structure

### Group Roles

- marketplace_buyer
- marketplace_seller
- marketplace_support
- marketplace_admin
- marketplace_auditor
- marketplace_app
- marketplace_owner

### Login Roles

- marketplace_app_login
- marketplace_admin_login
- marketplace_auditor_login

---

# Prerequisites

To run this project you will need:

- PostgreSQL 15+ or later
- Neon PostgreSQL database instance
- pgAdmin 4 or psql
- GitHub account (for repository access)

---

# Setup Instructions

## Step 1: Create a Neon Database

Create a PostgreSQL database in Neon.

The project was developed and tested using Neon PostgreSQL.

---

## Step 2: Configure Environment Variables

Create a local `.env` file using the provided `.env.example`.

Example:

```env
DATABASE_URL=postgresql://USERNAME:PASSWORD@HOSTNAME.neon.tech/DATABASE_NAME?sslmode=require

DB_HOST=HOSTNAME.neon.tech
DB_PORT=5432
DB_NAME=DATABASE_NAME
DB_USER=USERNAME
DB_PASSWORD=YOUR_PASSWORD
```

Never commit real credentials to GitHub.

---

## Step 3: Execute Database Script

Run:

```text
Source Code/SCIA SQL Statements.sql
```

This script creates:

- Tables
- Constraints
- Indexes
- Roles
- Grants
- Functions
- Triggers
- Row-Level Security Policies
- Monitoring Controls
- Recovery Verification Controls

---

## Step 4: Load Synthetic Data

Run:

```text
Source Code/seed_data.sql
```

The supplied seed data contains only synthetic records and no real personal or payment information.

---

# Execution Instructions

Execute project files in the following order:

### 1. Database Setup

```text
SCIA SQL Statements.sql
```

### 2. Synthetic Data

```text
seed_data.sql
```

### 3. Authorized Tests

```text
allowed_tests.sql
```

### 4. Denied Tests

```text
denied_tests.sql
```

### 5. Compare Results

```text
expected-results.pdf
```
---
---

# Security Features

## Authentication and Authorization

- Role-based permissions
- Login and NOLOGIN role separation
- Ownership separation
- Default privilege management
- PUBLIC permission revocation

## Data Protection

- Password hash storage
- Synthetic payment references
- SSL verification checks
- Least-privilege access controls

## Row-Level Security

Implemented protections include:

- Buyers can only view their own orders
- Sellers can only manage their own listings
- Sellers can only view fulfillment information related to their own products
- Message participants can only view their own conversations
- Support cases are restricted to reporting users, assigned staff, and approved reviewers

FORCE ROW LEVEL SECURITY is enabled on protected tables.

## Integrity Controls

- Primary keys
- Foreign keys
- UNIQUE constraints
- CHECK constraints
- Transaction controls
- Review validation trigger
- Order total validation trigger

## Secure Programming Controls

- Parameterized queries
- Input allowlisting
- Controlled error handling
- Purchase verification controls
- Transaction rollbacks

---

# Testing Instructions

The project contains both authorized and denied security tests.

## Authorized Tests

Tests include:

-	Seller edits own listing	
-	Buyer places an order	
-	Buyer views own order	
-	Seller views required fulfillment information	
-	Message participant reads conversation	
-	Auditor reads approved audit evidence	


Expected Result:

```text
Displayed or updated rows
```

---

## Denied Tests

Tests include:

-	Seller edits another seller listing	
-	Buyer reads another buyer order	
-	Unauthorized user reads messages	
-	Support staff accesses unrelated case	
-	Unapproved input changes SQL structure (SQL injection test)	
-	Application role alters an RLS policy	

Expected Result:

```text
Permission denied or no rows displayed.
```
---


---

# Synthetic Data

The project includes:

```text
Seed-Data/seed_data.sql
```

This script generates:

- Marketplace users
- User profiles
- Product listings
- Orders
- Order items
- Messages
- Reviews
- Support cases
- Audit records

No real customer, payment, or confidential data is included.

---

# Monitoring and Auditing

Security-relevant activity is recorded through:

- LOGIN_SUCCESS
- LOGIN_FAILURE
- ORDER_VIEW
- SUPPORT_CASE_ACCESS
- CASE_REVIEW
- ROLE_CHANGE
- POLICY_CHANGE
- BACKUP_CREATED
- BACKUP_VERIFIED
- BACKUP_RESTORED

Monitoring queries are included within the source code.

---

# Backup and Recovery

The project demonstrates:

- Backup creation logging
- Backup verification logging
- Restore verification logging
- Recovery validation queries
- Security configuration verification
- Audit log preservation validation

---

# Repository Security Requirements

The repository contains:

- `.gitignore`
- `.env.example`

The repository does not contain:

- Passwords
- API keys
- Private keys
- Connection strings with real credentials
- Real payment information
- Confidential records

Only placeholder values are used in configuration examples.

---

# Final Release

The final project submission is identified through:

```text
Final Commit:
SCIA 340 Final Submission
```


---

# Technologies Used

- PostgreSQL
- Neon PostgreSQL
- SQL
- PL/pgSQL
- GitHub
- Row-Level Security (RLS)
- Role-Based Access Control (RBAC)

---

# Learning Outcomes

This project demonstrates:

- Secure relational database design
- PostgreSQL access control implementation
- Least-privilege authorization
- Row-Level Security policy development
- Auditing and monitoring controls
- Backup and recovery planning
- Database security testing
- Secure database administration
