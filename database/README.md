# Database Setup

This directory contains the SQL schema for the Adevor application.

## Setup Instructions

1. Open your Supabase project dashboard
2. Navigate to SQL Editor
3. Copy and paste the contents of `schema.sql`
4. Run the script

This will create all necessary tables, indexes, Row Level Security policies, and triggers.

## Storage Buckets

After running the schema, create the following storage buckets in Supabase Dashboard > Storage:

1. **avatars** - Public access for user profile pictures
2. **request-photos** - Public access for request photos

## Important Notes

- The schema includes automatic user profile creation on signup via a trigger
- Row Level Security (RLS) is enabled on all tables
- Realtime is enabled for the messages table for live chat functionality

