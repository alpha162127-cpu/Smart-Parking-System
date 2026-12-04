# User Roles and Permissions (RBAC)

---

## 1. Role Definitions

| Role | Primary Client | Responsibility |
|---|---|---|
| **Driver** (`DRIVER`) | Driver Mobile App (Flutter) | Discover lots, manage personal vehicles, book & pay for parking, present QR pass at gate, view receipts/history. |
| **Parking Operator** (`OPERATOR`) | Operator Mobile App (Flutter) | Operate assigned parking facilities, scan Driver QR passes at entry/exit, handle walk-ins/overrides, manage bay maintenance. |
| **System Administrator** (`ADMIN`) | Admin Dashboard (Next.js) | Platform governance, lot & operator onboarding, pricing/commission oversight, refunds, dispute resolution, analytics, audit review. |

---

## 2. Permission Matrix

| Capability / Resource | Driver | Operator | System Admin |
|---|:---:|:---:|:---:|
| Search & view active parking lots | Yes | Yes | Yes |
| Manage own profile & FCM tokens | Yes | Yes | Yes |
| Manage own vehicles & favorite lots | Yes | No | Read-only (support) |
| Create booking, initiate payment, cancel own booking | Yes | No | Cancel/refund via Admin |
| View own booking QR pass & receipts | Yes | No | Masked audit view |
| View assigned lot occupancy & arrivals | No | Yes (assigned lots only) | Yes (all lots) |
| Scan QR pass for Entry / Exit | No | Yes (assigned lots only) | No |
| Record walk-in or manual gate override | No | Yes (assigned lots, logged) | Yes (with reason) |
| Collect/record overtime cash settlement | No | Yes (logged to ledger) | Audit |
| Toggle individual bay maintenance status | No | Yes (assigned lots only) | Yes |
| Create / approve / suspend parking lots | No | No | Yes |
| Configure platform commissions & global rules | No | No | Yes |
| Assign or revoke Operators to facilities | No | No | Yes |
| Issue full / partial payment refunds | No | No | Yes |
| View financial ledger & payout reports | No | Own lot summary only | Full platform |
| Suspend users & inspect immutable audit logs | No | No | Yes |

---

## 3. Authorization & Ownership Rules

1. **Strict Resource Ownership (Drivers):** Every `/bookings/:id`, `/vehicles/:id`, and `/payments/:id` endpoint enforces `resource.userId === authUser.id`. Drivers can never query another driver's QR token, plate number, or payment history.
2. **Facility Scoping (Operators):** Every `/operator/*` and `/gate/*` endpoint verifies an active `operator_assignments` record linking `authUser.id` to the target `lotId`. Scanning a QR code belonging to `Lot B` while operating `Lot A` must return `403 LOT_MISMATCH`.
3. **App Separation vs. Role Guard:** Even though Drivers and Operators use separate Flutter apps, the backend must enforce role claims (`@Roles('OPERATOR')`) on every endpoint—never rely on client UI hiding.
4. **Privileged Admin Actions:** Refunds, lot suspensions, user bans, and manual gate overrides require a non-empty `reason` string and atomically write an `audit_logs` entry inside the same database transaction.
5. **QR Token Scope:** A QR pass JWT/HMAC authorizes *only* gate validation for one specific `bookingId` and `lotId` within `[startAt - arrivalGrace, endAt + exitGrace]`. It cannot be exchanged for an auth session.
