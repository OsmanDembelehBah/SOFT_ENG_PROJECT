# TransitFlow SL — Commercial Motorcycle Union & Compliance Platform

A Flutter (Dart) mobile/web/desktop application for managing commercial motorcycle unions,
riders, stations, bikes, payments, safety inspections, and governance in Sierra Leone.
Backend is Supabase (PostgreSQL) with Prisma ORM tooling for schema management.

## Project Overview
- **Name:** TransitFlow SL
- **Version:** 2.0.0+1 (pubspec 1.0.0+1)
- **Country:** Sierra Leone (default city Freetown)
- **SDG alignment:** SDG 11 (Sustainable Cities) Target 11.2, SDG 8 (Decent Work)

## Features
- Authentication (Supabase auth + local profile)
- Rider registration & management
- Bike catalog & detail
- Station/zone management & permits
- Daily logs, payments, receipts
- Safety inspections
- Compliance disputes
- Governance (announcements, executive analytics)
- Audit trail logging
- Notifications

## Tech Stack
- Flutter 3.47.5, Dart ^3.13.4
- supabase_flutter ^2.18.3, provider ^6.1.5, intl, crypto, uuid, shared_preferences, flutter_svg, image_picker
- Backend: Supabase (PostgreSQL) + Prisma 6.5
- Lints: flutter_lints ^6.0.0

## Architecture
Flutter client (Provider state) -> SupabaseService -> Supabase PostgreSQL.
Local SQLite fallback via local_database.dart. Prisma schema in prisma/schema.prisma; SQL migrations in supabase/migrations.

```mermaid
flowchart LR
  UI[Flutter Views] --> C[Controllers]
  C --> S[Services]
  S --> SB[SupabaseService]
  SB --> DB[(Supabase PostgreSQL)]
  S --> LDB[(Local SQLite)]
```

## Folder Structure
- lib/config — app config/theme
- lib/controllers — auth, union controllers
- lib/data — bike catalog seed
- lib/database — local db + seed data
- lib/models — domain models
- lib/services — business services
- lib/views — screens
- lib/widgets — reusable widgets
- prisma/ — Prisma schema
- supabase/ — SQL setup, seed, migrations
- test/ — widget tests

## Database
PostgreSQL via Supabase. Schema defined in prisma/schema.prisma and supabase/migrations/20261124000000_transitflow_schema.sql. Tables include riders, bikes, stations, zones, permits, daily logs, payments, receipts, inspections, disputes, announcements, notifications, audit logs, profiles. See docs/DATABASE.md.

## Installation
Prerequisites: Flutter SDK (stable), Node.js (for Prisma), Git.

```powershell
flutter pub get
npm install   # in repo root for prisma client
flutter run
```

Windows PowerShell uses `;` not `&&`.

## Environment Variables
Configure via `--dart-define`:
- SUPABASE_URL (optional, has default)
- SUPABASE_ANON_KEY (optional, has default)

See .env.example.

## Testing
```powershell
flutter test
flutter analyze
```

## Security
Anon key embedded as default; rotate for production. RLS policies in Supabase migrations. Input validation in services.

## Deployment
Build with `flutter build apk/web/windows`. Configure Supabase project and env vars.

## Status
Core features implemented, some modules (executive analytics) partial. See docs.

## License
No license file present.
