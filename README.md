# Roommate Finder

A Flutter app to find verified roommates and rooms for rent.

## Features
- Browse and filter room listings (location, budget, gender preference)
- Post rooms for rent (host/owner role)
- Real-time chat with potential roommates
- Favorites and saved listings
- Admin dashboard for listing moderation
- Map view with nearby listings
- Review and rating system

## Tech Stack
- Flutter (Dart)
- Supabase (Auth, Database, Storage)
- flutter_map + geolocator (Location)

## Setup
1. Clone the repository
2. Run `flutter pub get`
3. Configure Supabase credentials in `.env` or via `--dart-define`
4. Run `flutter run`

## Roles
- **Renter**: Browse listings, send requests, chat
- **Host**: Post listings, manage requests
- **Admin**: Approve/reject listings, manage users
?
