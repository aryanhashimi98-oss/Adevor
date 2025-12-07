# Adevor Setup Guide

## Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- A Supabase account and project

## Step 1: Supabase Setup

1. Create a new project at [supabase.com](https://supabase.com)
2. Go to SQL Editor and run the SQL script in `database/schema.sql`
3. Go to Storage and create two buckets:
   - `avatars` (public access)
   - `request-photos` (public access)
4. Go to Authentication > Providers and enable Google OAuth (optional)
5. Copy your Supabase URL and anon key from Settings > API

## Step 2: Configure Flutter App

1. Open `lib/utils/config.dart`
2. Replace `YOUR_SUPABASE_URL` with your Supabase project URL
3. Replace `YOUR_SUPABASE_ANON_KEY` with your Supabase anon key

## Step 3: Install Dependencies

```bash
flutter pub get
```

## Step 4: Generate Code

The models use code generation. Run:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Step 5: Run the App

For web:
```bash
flutter run -d chrome
```

## Database Schema

The app uses the following tables:
- `users` - User profiles
- `advice_requests` - Renovation advice requests
- `professionals` - Professional profiles
- `bookings` - Consultation bookings
- `chats` - Chat conversations
- `messages` - Chat messages

All tables have Row Level Security (RLS) enabled for data protection.

## Google OAuth Setup (Optional)

1. In Supabase Dashboard, go to Authentication > URL Configuration
2. Add your callback URL: `YOUR_DOMAIN/auth/callback`
3. Configure Google OAuth in Authentication > Providers

## Troubleshooting

- If you get import errors, run `flutter pub get` again
- If models aren't working, run `build_runner` again
- Check Supabase logs for database errors
- Ensure RLS policies are correctly set up

