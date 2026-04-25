# API Contract (V1)

Base URL: `http://localhost:4000`

Auth header for protected routes:
- `Authorization: Bearer <token>`

## Auth
- `POST /auth/signup`
  - body: `{ "email": "user@email.com", "password": "password123", "name": "Angel", "timezone": "America/Mexico_City" }`
- `POST /auth/login`
  - body: `{ "email": "user@email.com", "password": "password123" }`

## Activities
- `GET /activities?date=2026-04-25`
- `POST /activities`
  - body: `{ "title": "Workout", "durationMin": 45, "notes": "Leg day", "date": "2026-04-25T18:30:00.000Z", "categoryId": null }`
- `PATCH /activities/:id`
- `DELETE /activities/:id`

## Categories
- `GET /categories`
- `POST /categories`
  - body: `{ "name": "Health", "color": "#34D399" }`
- `PATCH /categories/:id`

## Goals and Streaks
- `GET /goals`
- `POST /goals`
  - body: `{ "title": "Move Daily", "targetMinutes": 60, "active": true }`
- `GET /streaks`

## Reports
- `GET /reports/daily`
- `GET /reports/weekly`
- `GET /reports/monthly`

## Reminders
- `GET /reminders`
- `POST /reminders`
  - body: `{ "title": "Evening walk", "timeOfDay": "19:30", "enabled": true }`
- `PATCH /reminders/:id`
