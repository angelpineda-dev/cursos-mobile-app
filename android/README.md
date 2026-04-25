# Android App (Kotlin + Compose) Starter

This folder contains the target structure for the native Android app.

## Planned Modules
- `auth`: sign up/login/token handling
- `activities`: activity logging and history
- `goals`: goals and streaks
- `reports`: charts and summaries

## Implemented Scaffold
- Core API contract interfaces in `app/src/main/java/com/cursosapp/core/network`
- Shared models in `app/src/main/java/com/cursosapp/core/models`
- Auth state/viewmodel scaffold in `app/src/main/java/com/cursosapp/features/auth`
- Activities state/viewmodel scaffold in `app/src/main/java/com/cursosapp/features/activities`
- Home Compose entry screen scaffold in `app/src/main/java/com/cursosapp/features/home`
- Retrofit-backed client (`ApiService`, `RetrofitApiClient`, `NetworkModule`)
- Compose app root flow (`AppRoot`) for auth -> activities

## Next Steps
1. Initialize Android Studio project in this folder.
2. Wire these files into the Android Studio project module.
3. Add dependencies: Retrofit, Gson converter, Compose Material3, Kotlin coroutines.
4. In `MainActivity`, call `setContent { AppRoot() }`.
5. Add reminder notifications with runtime permission handling.
