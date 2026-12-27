# mnyet

**mnyet** — "where to find what" — is a Flutter mobile app giving physical marketplaces visibility in Ethiopia.

Instead of only advertising individual products on social media, mnyet gives the marketplace itself a presence: the place, what is inside it, and why it is worth visiting in person. In Explore, market owners post videos of their marketplace so customers can see the place before they travel to it.

> Status: early development. This is a personal project by Fozia Kassa. The design and feature set are still evolving, and some flows still need backend endpoints to become fully real.

## The idea

- **Place first, not buy-and-sell** — the goal is an in-person visit, not checkout in the app
- **Video-first Explore** — owner-posted walk-through videos of markets, malls, and shopping areas
- **Structured guide to what is inside** — marketplace type first, then the categories and services inside it
- **Amharic-first, low-data design direction** — built for Ethiopian users, connectivity, and languages (English / አማርኛ)

## Current app screens

- Splash
- Sign-in and sign-up
- Home
- Explore
- Listing / place detail
- Favorites
- Profile, with an English / አማርኛ language toggle

## Tech stack

- [Flutter](https://flutter.dev/) and Dart (SDK `^3.13.3`)
- BLoC state management (`flutter_bloc`)
- `go_router` for routing, including detail routes by ID (`/details/:id`)
- Dio for API requests
- `flutter_dotenv` for environment configuration
- `shared_preferences` for local storage and token storage
- Google Fonts — Inter for UI text, with Noto Sans Ethiopic fallback for Amharic; Pacifico is used only for the wordmark on Splash and Sign-in
- Primary colour: `#2C698D`

## Project structure

```text
lib/
  main.dart                 App entry point
  routes/                   Route definitions (go_router)
  feature/
    splash/                 Splash screen
    auth/                   Sign-in and terms
    signup/                 Sign-up
    home/                   Home
    explore/                Explore feed
    details/                Listing / place detail
    favorites/              Favorites
    profile/                Profile
    main_shell/             Main shell with bottom navigation
  domain/model/             Data models (user, auth responses)
  repository/               API client, app config, token storage,
                            user and category repositories
  shared/
    constant/               Colours, theme, network and app constants
    widgets/                Shared widgets (bottom nav, listing card)
    sample_listings.dart    Sample data used during development
```

## Getting started

```bash
git clone https://github.com/foziakassa/mnyet.git
cd mnyet
flutter pub get
```

Create a `.env` file in the project root with the API configuration the app expects (see `lib/repository/app_config.dart` and `lib/shared/constant/network.dart`). Do not commit real secrets.

Then run the app:

```bash
flutter analyze
flutter run
```

Build a release APK:

```bash
flutter build apk --release
```

## Related repository

- [mnyet_backend](https://github.com/foziakassa/mnyet_backend) — TypeScript backend API for mnyet

## Author

Built by [Fozia Kassa](https://github.com/foziakassa), software engineer based in Addis Ababa, Ethiopia.
