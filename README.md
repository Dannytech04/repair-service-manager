# DIZZZY Repair & Service Manager (Flutter Mobile App)

**[Download Android APK (v1.0.0)](https://github.com/Dannytech04/repair-service-manager/releases/latest)**

An offline-first Flutter workshop and service-center management application built with relational **SQLite** tables (`customers` + `repair_tickets`) for tracking laptop, PC, Android, and iPhone repairs, multi-stage repair statuses, and customer billing.

## Key Features
- **Relational SQLite Architecture:** Links `repair_tickets` to `customers` via foreign keys (`ON DELETE CASCADE`) and `INNER JOIN` queries.
- **Workshop Dashboard:** Real-time metrics for Active Jobs, Ready-for-Pickup devices, Collected Revenue, and Outstanding Balances (`₦` / `$` toggle).
- **Repair Stage Stepper:** One-tap status updates across `Diagnosing`, `Awaiting Parts`, `In Repair`, `Ready`, and `Delivered`.
- **Ticket Search & Filtering:** Filter jobs by status or search by ticket code, customer name, device model, or fault description.
- **Customer Directory:** Manage client contact records, view linked job counts, and create tickets for new or repeat customers.

## Tech Stack
- **Framework:** Flutter & Dart (Material 3 Light & Dark Themes)
- **Local Database:** `sqflite` with foreign-key enforcement & `shared_preferences`
- **Testing:** `flutter_test` & `sqflite_common_ffi` unit and widget tests