# iOS SwiftUI Starter (Implemented)

This folder now includes a runnable SwiftUI code skeleton for:
- Signup/Login
- Session management
- Activity list
- Create activity form
- Tag manager (create + list tags)
- Goals + streak tracking
- Calendar/day history view
- Reminders + notification permission flow
- Progress reports by period and category
- Backend API integration (`http://localhost:4000`)

## Files
- `CursosApp.swift` app entry
- `Models/` API models
- `Networking/APIClient.swift` backend client
- `ViewModels/` auth + activity + goals + history + reminders + reports state
- `Views/` root, auth, home, create activity, category manager, goals, history, reminders, reports

## Run in Xcode
1. Create a new iOS App project in Xcode (SwiftUI, Swift).
2. Set product name to `CursosApp`.
3. Copy these files into the generated project target.
4. Ensure backend is running locally on port `4000`.
5. If testing on a physical device, replace `localhost` in `APIClient.swift` with your machine LAN IP.

## Next iOS step
- Add categories, goals/streaks, reminders, and reports tabs.
