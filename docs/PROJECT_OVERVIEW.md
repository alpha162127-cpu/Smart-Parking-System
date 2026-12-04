# SmartParkingSystem — Project Overview

> **Document Status:** Sprint 0 (Discovery & Architecture Baseline)  
> **Scope:** Separates **Currently Implemented** UI prototype assets from **Planned** full-stack platform capabilities.

---

## 1. Vision & Problem Statement

SmartParkingSystem is evolving from an initial Flutter driver UI prototype (`smart_parking_system`) into an end-to-end, real-time urban parking platform. The platform connects **Drivers** looking for reliable, pre-bookable parking spaces with **Parking Operators** managing physical lots/gates and **System Administrators** overseeing platform operations, settlements, and compliance.

---

## 2. Current State vs. Planned Platform

### 2.1 Currently Implemented (Existing Repository)
The existing workspace (`c:\Smart Parking System`) contains a single Flutter mobile/web UI prototype focused on the core Driver booking journey:
- **Flutter Project:** `smart_parking_system` (`v1.0.0+1`, Dart SDK `^3.5.3`, Material 3, `Plus Jakarta Sans` typography, orange-accented `#FA5A2A` design system).
- **Implemented UI Flows (4 primary screens + 1 modal sheet):**
  1. `HomeFlowScreen`: State-based screen switcher with desktop iPhone bezel preview (`390x780`) and mobile `BottomNavigationBar`.
  2. `MapExploreScreen`: Custom vector map (`CustomMapView`), top booking summary card, vehicle type toggle (car/two-wheeler), GPS locate button, and horizontal `PageView` parking carousel.
  3. `SearchScreen`: Live substring filtering over a local list of 4 hardcoded parking spots.
  4. `ParkingDetailScreen`: Interactive calendar grid, 2×2 `CarType` selector with price multipliers, `DurationSliderWidget` (0–12 hrs), arrival `TimeOfDay` picker, calculated departure time, and live cost calculation.
  5. `WelcomeGateSheet` & `ParkingConfirmedScreen`: Gate welcome bottom sheet leading to a digital booking pass displaying a `QrImageView` pass, booking metadata, copyable booking ID, and a support bottom sheet.
- **No Backend / No Persistence:** All parking spots, availability counts, bookings, vehicle plates, and `"Paid"` badges are hardcoded in-memory mock data.

### 2.2 Planned System (Target Platform)
The complete production system will consist of four coordinated applications backed by a unified API and real-time event layer:

| Component | Planned Technology Stack | Primary Users |
|---|---|---|
| **Driver Mobile App** | Flutter & Dart (preserving and refactoring existing UI) | Drivers |
| **Parking Operator Mobile App** | Flutter & Dart (shared core/design packages) | Parking Operators / Gate Attendants |
| **Backend API & Real-Time Engine** | NestJS, Node.js, TypeScript, Prisma ORM, Socket.IO | All clients |
| **Primary Database & Geospatial** | PostgreSQL + PostGIS | Backend services |
| **Caching, Locks & Job Queues** | Redis + BullMQ | Backend services |
| **Admin Dashboard** | Next.js, TypeScript, Tailwind CSS, shadcn/ui | System Administrators |
| **Mapping & Geolocation** | Google Maps or Mapbox SDK + server-side PostGIS spatial queries | Driver App & Admin Dashboard |
| **Push Notifications** | Firebase Cloud Messaging (FCM) | Driver & Operator Apps |
| **Payments** | Chapa or Telebirr (provider-abstracted adapter, depending on availability) | Driver App & Backend |
| **Access Control** | Cryptographically signed QR pass generation (Driver/Backend) & camera scanning (Operator App) | Driver & Operator Apps |

---

## 3. Core User Roles

1. **Driver:** Discovers nearby parking lots on a live map, searches and filters by availability/vehicle size/price, books and pays digitally, receives a signed QR pass, navigates to the lot, and receives session/expiry notifications.
2. **Parking Operator:** Manages assigned parking facilities, views real-time occupancy and incoming reservations, scans Driver QR codes for entry check-in and exit check-out, handles walk-in vehicles or manual overrides, and monitors daily lot revenue.
3. **System Administrator:** Manages operator onboarding and KYC/lot approval, configures platform pricing/commission rules, monitors live system health, audits payments and payouts, handles disputes/refunds, and manages users and RBAC policies.

---

## 4. Design & Product Principles

- **Preserve Visual Identity:** Retain the clean white-surface, high-contrast `#1E2022` typography and `#FA5A2A` primary orange visual language established in the initial Flutter UI.
- **Regionalization Readiness:** The initial prototype contains hardcoded Indian sample data (Gurugram/Ashok Nagar addresses, `₹` INR currency, `+91` phone numbers, `DL 04 AS 3422` plate). Because planned payment providers are **Chapa / Telebirr**, the production architecture will externalize currency (`ETB` / configurable ISO currency), locale, phone formats, and sample coordinates.
- **No Fake Integrations:** Payment gateways, live map tiles, authentication, and backend persistence will only be marked operational once wired to real sandbox/production providers and verified contracts.
- **Incremental Evolution:** Refactor the existing Flutter codebase cleanly into feature-based modules without deleting or discarding existing screens and custom widgets.

---

## 5. Documentation Index

| Document | Purpose |
|---|---|
| [EXISTING_PROJECT_AUDIT.md](./EXISTING_PROJECT_AUDIT.md) | File-by-file technical audit of the existing Flutter repository |
| [FUNCTIONAL_REQUIREMENTS.md](./FUNCTIONAL_REQUIREMENTS.md) | Detailed functional requirements across Driver, Operator, Admin, and Backend |
| [NON_FUNCTIONAL_REQUIREMENTS.md](./NON_FUNCTIONAL_REQUIREMENTS.md) | Performance, security, reliability, geospatial accuracy, and observability targets |
| [SYSTEM_ARCHITECTURE.md](./SYSTEM_ARCHITECTURE.md) | End-to-end architecture, real-time flows, and recommended Flutter folder structure |
| [DATABASE_DESIGN.md](./DATABASE_DESIGN.md) | PostgreSQL + PostGIS + Prisma logical schema and indexing strategy |
| [API_DESIGN.md](./API_DESIGN.md) | REST endpoints, Socket.IO real-time events, webhooks, and error conventions |
| [USER_ROLES_AND_PERMISSIONS.md](./USER_ROLES_AND_PERMISSIONS.md) | RBAC matrix, ownership boundaries, and security enforcement rules |
| [DEVELOPMENT_ROADMAP.md](./DEVELOPMENT_ROADMAP.md) | Phased sprint roadmap from Sprint 1 through production launch |
