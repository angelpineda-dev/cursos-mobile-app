# CursosApp Daily Activity Tracker

Monorepo scaffold for a daily activity tracker with:
- `backend`: Node.js + TypeScript API
- `ios`: iOS native app structure (SwiftUI targets)
- `android`: Android native app structure (Kotlin/Compose targets)

## Quick Start (Backend)

1. `cd backend`
2. `cp .env.example .env`
3. `npm install`
4. `npm run prisma:generate`
5. `npm run prisma:migrate`
6. `npm run dev`

API runs at `http://localhost:4000`.

## Included V1 API Modules

- Auth (`/auth/signup`, `/auth/login`)
- Activities (`/activities`)
- Categories (`/categories`)
- Goals (`/goals`, `/streaks`)
- Reports (`/reports/daily|weekly|monthly`)
- Reminders (`/reminders`)

## Notes

- Mobile folders currently include starter structure and API integration plan files.
- Next step is to initialize full native projects (`xcodeproj` / Gradle app) and wire screens to the API.
