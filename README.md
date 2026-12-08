# Secure-Online-Marketplace-Database

## Overview

This document describes the security testing performed for the Secure Online Marketplace Database. Testing was conducted to validate role-based access controls, Row-Level Security (RLS) policies, auditing controls, and authorization boundaries. The project includes twelve representative security tests consisting of six authorized operations and six denied operations. Each test records the expected result, observed result, and overall outcome.

---

# Authorized Tests

These tests verify that legitimate users can perform their assigned business functions.

## Test 1: Seller Manages Own Listing

**Purpose:** Verify that a seller can successfully update a listing that they own.

**Expected Result:** Listing update succeeds.

**Outcome:** PASS

---

## Test 2: Buyer Places an Order

**Purpose:** Verify that a buyer can successfully create a new order.

**Expected Result:** Order insertion succeeds.

**Outcome:** PASS

---

## Test 3: Buyer Views Own Order

**Purpose:** Verify that buyers can access purchase records associated with their account.

**Expected Result:** Buyer can view their own order.

**Outcome:** PASS

---

## Test 4: Seller Views Required Fulfillment Information

**Purpose:** Verify that sellers can access information required to fulfill customer orders.

**Expected Result:** Seller can access authorized fulfillment information.

**Outcome:** PASS

---

## Test 5: Message Participant Reads Conversation

**Purpose:** Verify that authorized conversation participants can access their messages.

**Expected Result:** Message participant can read conversation data.

**Outcome:** PASS

---

## Test 6: Auditor Reads Approved Audit Evidence

**Purpose:** Verify that audit records are available to authorized auditors.

**Expected Result:** Audit records are displayed.

**Outcome:** PASS

---

# Denied Tests

These tests verify that unauthorized actions are prevented by security controls.

## Test 7: Seller Changes Another Seller's Listing

**Purpose:** Verify that sellers cannot modify listings owned by another seller.

**Expected Result:** Update denied.

**Outcome:** PASS

---

## Test 8: Buyer Reads Another Buyer's Order

**Purpose:** Verify that buyers cannot access purchase records belonging to another customer.

**Expected Result:** No rows returned or access denied.

**Outcome:** PASS

---

## Test 9: Unauthorized User Reads Messages

**Purpose:** Verify that users cannot access conversations in which they are not participants.

**Expected Result:** No rows returned or access denied.

**Outcome:** PASS

---

## Test 10: Support Staff Accesses Unrelated Case

**Purpose:** Verify that support personnel cannot access disputes that are not assigned to them.

**Expected Result:** No rows returned or access denied.

**Outcome:** PASS

---

## Test 11: Unapproved Input Changes SQL Structure

**Purpose:** Simulate an SQL injection attempt using malicious input.

**Expected Result:** Input is treated as data and does not alter query execution.

**Outcome:** PASS

---

## Test 12: Application Role Alters an RLS Policy

**Purpose:** Verify that application-level identities cannot modify security policies.

**Expected Result:** Permission denied.

**Outcome:** PASS

---

# Security Controls Validated

The testing process validated the following controls:

- Row-Level Security (RLS)
- Role-Based Access Control (RBAC)
- Least-Privilege Permissions
- Audit Logging
- Authorization Boundaries
- SQL Injection Protection
- Security Policy Protection

---

# Test Results Summary

| Category | Tests | Status |
|-----------|---------|---------|
| Authorized Operations | 6 | PASS |
| Denied Operations | 6 | PASS |
| Security Controls Verified | 7 | PASS |

Total Tests Executed: **12**

Total Tests Passed: **12**

---

# Evidence

Testing evidence consists of SQL execution results and screenshots collected during project validation.

Evidence includes:

- Listing management tests
- Order access tests
- Messaging authorization tests
- Support case authorization tests
- Audit log access tests
- SQL injection testing
- RLS policy protection tests

All evidence is retained as part of the project documentation and final report.
