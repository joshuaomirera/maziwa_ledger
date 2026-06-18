# 🥛 Maziwa Ledger (MilkFlow)

> A robust, local-first Flutter application designed to synchronise bookkeeping between a consumer and a small-scale dairy producer. The app manages pre-paid balances, credit-based consumption, and payment reconciliation for informal market interactions.

---

## 📋 Table of Contents

1. [Overview](#overview)
2. [Executive Summary](#executive-summary)
3. [Objectives](#objectives)
4. [User Personas](#user-personas)
5. [User Stories](#user-stories)
6. [Functional Requirements](#functional-requirements)
7. [Non-Functional Requirements](#non-functional-requirements)
8. [Data Models](#data-models)
9. [Technical Stack](#technical-stack)
10. [UI/UX Design](#uiux-design)
11. [Development Phases](#development-phases)
12. [Risks & Mitigations](#risks--mitigations)
13. [Future Roadmap (v2.0)](#future-roadmap-v20)
14. [Using This Document with AI](#using-this-document-with-ai)

---

## Overview

### Problem

Milk is bought daily from a farm in varying quantities (1–4 litres). Payments are made in advance (e.g., 5,000 KES) with the expectation that the balance lasts about a month. The farmer's record-keeping is inconsistent, leading to discrepancies between the buyer's and farmer's accounts. Additionally, the farmer sometimes allows customers to take milk on credit up to a configurable limit (e.g., 1,000 KES) before requesting payment.

### Solution

A mobile app (Flutter) that records every milk purchase and payment, maintains a running zero-centred balance, and syncs data between buyer and farmer. It supports cash and M-Pesa Paybill payments (with transaction reference IDs) and handles both pre-paid balance and credit states.

---

## Executive Summary

In informal dairy trade, record-keeping is often manual and prone to error. **Maziwa Ledger** acts as a *Personal Black Box* for the consumer — tracking daily milk intake against a floating balance that supports both pre-payments and credit limits. The app's goal is to eliminate disputes, reduce friction in the buyer-farmer relationship, and serve as a practical Flutter learning project.

---

## Objectives

| # | Objective | Description |
|---|-----------|-------------|
| 1 | **Balance Accuracy** | Real-time visibility of account health (pre-paid vs. debt state). |
| 2 | **One-Tap Logging** | Rapid entry for standard volumes via preset quick-action buttons. |
| 3 | **Conflict Resolution** | Shareable summaries to reconcile records with the farmer face-to-face. |
| 4 | **Payment Tracking** | Log Cash and M-Pesa Paybill transactions with reference/transaction IDs. |
| 5 | **Offline-First** | Core features must work without internet connectivity. |

---

## User Personas

| Persona | Description | Goals |
|---------|-------------|-------|
| **Buyer** | Buys milk daily. Pre-pays in bulk or uses credit. | Quickly record daily purchases and payments. Check remaining balance/credit. Ensure records match farmer's. |
| **Farmer** | Supplies milk. Tracks payments and milk taken. | Verify buyer's records. See payment details (including M-Pesa codes). Monitor credit usage per customer. |

---

## User Stories

1. **As a buyer**, I want to quickly record today's milk purchase so that my balance is updated immediately.
2. **As a buyer**, I want to see my current balance and remaining credit so I know when to make another payment.
3. **As a buyer**, I want to record a payment via M-Pesa with the transaction code so that the farmer can verify it.
4. **As a buyer**, I want to log missed days by back-dating purchases to maintain a chronological audit trail.
5. **As a buyer**, I want to know how much credit I have left so I can plan my payments.
6. **As a farmer**, I want to see all transactions (purchases and payments) so that I can confirm the buyer's records.
7. **As a farmer**, I want to be notified when a new payment is added so I can verify the M-Pesa code.
8. **As a farmer**, I want to see when a customer has reached their credit limit so I can request payment before allowing further milk.
9. **As both**, I want the app to work offline so I can use it even in areas with poor network.
10. **As both**, I want to configure the credit limit and price per litre (in case terms change).

---

## Functional Requirements

### 1. The Floating Balance (Zero-Centred Ledger)

The app uses a **zero-centred ledger** to manage the trust-based buyer-farmer relationship:

| State | Balance | Meaning |
|-------|---------|---------|
| **Pre-paid** | `> 0 KES` | Farmer owes the buyer milk. |
| **Settled** | `= 0 KES` | Account is even. |
| **Credit** | `< 0 KES` | Buyer owes the farmer money. |

**Balance Formula:**

$$\text{Current Balance} = \sum(\text{Payments}) - \sum(\text{Litres} \times \text{Price per Litre})$$

- **Credit limit enforcement:** Block purchases that would push the balance beyond `-creditLimit` and display a warning.
- If balance is negative, display **Remaining Credit** = `creditLimit + balance`.

### 2. Daily Consumption Logging

- **Presets:** Quick-action buttons for `1.0L`, `1.5L`, `2.0L`, `3.0L`, `4.0L`.
- **Manual Override:** Support for irregular volumes (e.g., `0.5L`, `2.25L`), input via slider (0.5–5, step 0.5) or numeric entry.
- **Back-dating:** Date picker (default today) to log missed days.
- **Cost Preview:** Show calculated cost before saving (`quantity × price per litre`).
- **Notes Field:** Optional free-text notes per purchase entry.
- **Block on Limit:** "Save" button disabled with a warning if purchase would exceed credit limit.

### 3. Payment Management

- **Input:** Date, amount (KES), payment method.
- **M-Pesa Paybill:**
  - Dedicated field for M-Pesa Transaction ID (alphanumeric, 10–12 characters).
  - Tap-to-copy transaction code for verification against M-Pesa statement or Safaricom records.
- **Cash:** Toggle for physical cash payments with an optional "Recipient" note.
- Payment adds to balance, reducing debt or increasing pre-paid credit.

### 4. Transaction History

- Chronological list (descending by date) of all purchases and payments.
- Each entry shows: date, type, quantity (if purchase), amount (KES), payment method, balance after transaction.
- **Filtering:** By date range and transaction type (all / purchases / payments).
- **Export:** Generate formatted text or PDF summaries (for WhatsApp sharing or offline records).

### 5. Balance & Credit Alerts

| Alert | Trigger | Colour |
|-------|---------|--------|
| Low Balance Warning | Positive balance drops below configurable threshold (default 500 KES) | Amber |
| Credit Warning | Remaining credit drops below configurable threshold (default 200 KES) | Amber → Red |
| Credit Limit Exceeded | Purchase blocked | Red |

### 6. Farmer's Quick-View Screen

- High-contrast, simplified screen showing **Current Status** and the last 5 transactions.
- Designed for fast face-to-face verification with the farmer.

### 7. Reconciliation & Sync

- Two-way sync between buyer and farmer devices via **Firebase Firestore** (v2.0 default; optional in v1.0).
- Offline capability: record transactions while offline; sync when connectivity returns.
- Conflict resolution: last-write-wins (simple) or manual resolution via admin screen.
- **M-Pesa verification:** tap transaction code → copy to clipboard.
- **Export:** CSV/PDF/text for WhatsApp sharing or manual reconciliation.

### 8. Settings

| Setting | Default | Description |
|---------|---------|-------------|
| Milk price per litre | 70 KES | Editable; price history tracked in v2.0. |
| Credit limit | 1,000 KES | Configurable per agreement. |
| Low balance threshold | 500 KES | Triggers pre-paid balance warning. |
| Credit warning threshold | 200 KES | Triggers credit-running-low warning. |
| Reset data | — | Admin only (soft delete). |
| Sync status | — | Cloud icon indicator. |

---

## Non-Functional Requirements

| Requirement | Description |
|-------------|-------------|
| **Platform** | Android primary; Windows Desktop secondary (Flutter). iOS optional. |
| **Performance** | App must load and remain responsive with 500+ transactions. |
| **Offline Support** | Core features (log purchases, view history) must work without internet. |
| **Security** | Firestore rules restrict write access to authenticated users only. M-Pesa codes encrypted at rest (Firestore default encryption). |
| **Usability** | Minimal taps to record a purchase; thumb-zone-focused button placement. |
| **Reliability** | No data loss on crash; transactions saved locally before any sync. |

---

## Data Models

### Transaction

```dart
class Transaction {
  final String id;           // UUID — unique entry identifier
  final DateTime timestamp;  // Date of consumption or payment
  final double amount;       // KES — negative for milk cost, positive for payment
  final TransactionType type; // consumption | payment
  final PaymentMethod? method; // cash | mpesa | none
  final String? reference;   // M-Pesa Transaction ID or freeform notes
  final double? quantity;    // Litres — only for consumption entries
  final String? notes;       // Optional free-text
  final double balanceAfter; // Running balance snapshot after this transaction
  final DateTime createdAt;
  final DateTime updatedAt;
}

enum TransactionType { consumption, payment }
enum PaymentMethod { cash, mpesa, none }
```

### App Settings

```dart
class AppSettings {
  final double milkPricePerLitre;    // default: 70.0
  final double creditLimit;          // default: 1000.0
  final double lowBalanceThreshold;  // default: 500.0
  final double creditWarningThreshold; // default: 200.0
  final DateTime? lastSync;
}
```

---

## Technical Stack

### v1.0 (Local-First)

| Component | Technology | Notes |
|-----------|------------|-------|
| **Framework** | Flutter 4.x | Android + Windows Desktop targets |
| **State Management** | Riverpod | Reactive balance and history updates |
| **Local Database** | SQLite via `sqflite` | Local offline-first persistence for transactions and settings |
| **Date/Time** | `intl` package | Formatting and localisation |
| **Export** | Planned: `pdf` / `share_plus` | Export/share support is a future enhancement |

### v2.0 (Cloud Sync)

| Component | Technology | Notes |
|-----------|------------|-------|
| **Backend & Sync** | Firebase Firestore | Two-way sync, offline persistence |
| **Authentication** | Firebase Auth | Shared or role-based accounts |
| **M-Pesa (Optional)** | Safaricom Daraja API | Auto-validation of transaction codes |

**Development Environment:** Windows 10/11 with Android Studio or VS Code. Android emulator and physical Android device for testing.

---

## UI/UX Design

### Design Principles

- **Thumb-Zone Focused:** Primary logging buttons placed at the bottom for one-handed use.
- **State-Based Colour Coding:**
  - 🟢 **Green** — Pre-paid / positive balance.
  - 🟡 **Amber** — Negative balance within credit limit (debt, but manageable).
  - 🔴 **Red** — Credit limit exceeded or critically low.
- **Offline-First:** No network dependency for core logging. Sync status indicated by a cloud icon.

### Screen Map

#### 1. Home Screen
- Large balance card (green/amber/red based on state).
- Credit usage progress bar or gauge (visible when balance is negative).
- **Two primary CTAs:** "Buy Milk" and "Add Payment".
- Recent transactions list (last 5 entries).
- Contextual warnings (low balance / credit limit approaching).
- Sync status indicator (cloud icon, top bar).

#### 2. Add Milk Purchase Screen
- Date picker (default: today; supports back-dating).
- **Preset quick-action buttons:** `1.0L`, `1.5L`, `2.0L`, `3.0L`, `4.0L`.
- Slider or numeric input for custom volumes (0.5–5L, step 0.5).
- Live cost preview (`litres × price per litre`).
- Optional notes field.
- "Save" button — disabled with warning if purchase would exceed credit limit.

#### 3. Add Payment Screen
- Date picker.
- Amount field (KES).
- Payment method toggle: **Cash** / **M-Pesa**.
- If M-Pesa: transaction ID field (validated for length and alphanumeric format).
- If Cash: optional "Recipient" note.
- "Save" button.

#### 4. Transaction History Screen
- Chronological list (descending by date).
- Filter chips: All / Purchases / Payments.
- Tap a transaction for full detail (edit / soft-delete, admin only).
- Planned: date-range filtering and export summary support.

#### 5. Farmer's Quick-View Screen
- High-contrast, large-text layout.
- Displays: Current Balance status, last 5 transactions.
- M-Pesa transaction IDs tappable to copy.
- Designed for face-to-face verification.

#### 6. Settings Screen
- Edit: milk price per litre, credit limit, warning thresholds.
- Sign out / manage sync (v2.0).
- Reset data (admin confirmation required).

#### 7. Reconciliation Screen *(v2.0)*
- Side-by-side comparison of buyer vs. farmer records.
- Highlighted discrepancies.

---

## Development Phases

### Phase 1 — Foundation (Week 1)
- Set up Flutter project structure, Isar database, Riverpod providers.
- Implement `Transaction` and `AppSettings` models.
- Create home screen with static/dummy balance display.

### Phase 2 — Core Transactions (Week 2)
- Build Add Purchase and Add Payment screens.
- Implement zero-centred balance calculation.
- Enforce credit limit with UI feedback.
- Display transaction history with filtering.

### Phase 3 — Polish & Alerts (Week 3)
- State-based colour theming (green / amber / red).
- Low-balance and credit warnings.
- Back-dating support.
- Settings screen for price, credit, and warning thresholds.
- Planned: Farmer's Quick-View screen and export summary support.

### Phase 4 — Sync & Authentication (Week 4) *(Optional v1.0, Required v2.0)*
- Integrate Firebase Authentication.
- Two-way Firestore sync with offline persistence.
- Handle offline → online conflict resolution.
- Sync status indicator.

### Phase 5 — Testing & Pilot (Week 5)
- Test on multiple Android devices and Windows Desktop.
- Deploy to buyer and farmer devices.
- Gather real-world feedback; fix bugs.

---

## Risks & Mitigations

| Risk | Mitigation |
|------|------------|
| Data loss during sync | Keep local Isar copy; sync is additive. Use Firestore offline persistence. |
| Farmer accidentally deletes data | Implement soft delete; admin-only hard delete with confirmation prompt. |
| M-Pesa codes entered incorrectly | Validate length (10–12 chars) and alphanumeric format; confirm before save. |
| Persistent discrepancies | Provide a "Manual Adjustment" transaction type to correct balance without hiding history. |
| Credit limit misconfiguration | Display clear warnings; farmer can adjust limit in Settings. |
| Price per litre changes | Settings allow price edits; future versions track price history per date range. |

---

## Future Roadmap (v2.0)

| Feature | Description |
|---------|-------------|
| **SMS Scraping** | Auto-detect M-Pesa confirmation messages to prompt payment logging. |
| **Push Notifications** | Alert farmer when a new payment is added; notify buyer on low balance. |
| **Price History** | Support price-per-litre changes over time with correct historical cost calculation. |
| **Cloud Backup** | Optional Firebase Firestore sync for multi-device data safety. |
| **M-Pesa API Validation** | Auto-validate transaction codes via Safaricom Daraja API. |
| **QR Code Sync** | QR code export/import of transactions for manual sync without internet. |
| **Web Dashboard** | Farmer-facing web view for account management. |
| **Multi-Customer Support** | Extend to manage multiple buyer accounts from a single farmer dashboard. |
| **Reconciliation Screen** | Side-by-side buyer vs. farmer record comparison with diff highlighting. |

