# Service Listings System - Implementation Guide

This guide explains how professionals can create listings (like "Electrical Consultation") that users can browse and book directly.

## Overview

**Flow:**
1. Professional creates a service listing (e.g., "Electrical Consultation - $75/hour")
2. Users browse available listings
3. Users select a listing and book an available time slot
4. Booking is created and the slot is automatically excluded from availability

## Database Setup

### Step 1: Run Schema

Run `database/service_listings_schema.sql` in your Supabase SQL Editor:

```sql
-- This creates:
-- 1. service_listings table
-- 2. Updates bookings table to support listing_id
-- 3. RLS policies
-- 4. Indexes for performance
```

### Step 2: Verify Tables

You should now have:
- `service_listings` - Where professionals post their services
- `bookings` - Updated with `listing_id` column

## Usage Flow

### For Professionals: Create a Listing

1. Navigate to "Giving Advice" → "Create Listing"
2. Fill in:
   - Title (e.g., "Electrical Consultation")
   - Category (e.g., "Electrical")
   - Description
   - Price Type (Hourly or Fixed)
   - Price
   - Duration (if fixed price)
   - Location (optional)
3. Click "Create Listing"
4. Set availability slots (use Availability Management page)

### For Users: Browse and Book

1. Navigate to "Browse Services" (or add link to navigation)
2. Browse listings by category
3. Click on a listing to see details
4. Click "Book Now"
5. Select date range
6. Choose an available time slot
7. Confirm booking

## Files Created

### Models
- `lib/models/service_listing_model.dart` - Service listing model

### Services
- `lib/services/service_listing_service.dart` - CRUD operations for listings

### Providers
- `lib/providers/service_listing_provider.dart` - Riverpod providers

### UI Pages
- `lib/ui/pages/create_listing_page.dart` - Create/edit listings (professionals)
- `lib/ui/pages/listings_browse_page.dart` - Browse all listings (users)
- `lib/ui/pages/listing_detail_page.dart` - View listing details
- `lib/ui/pages/book_listing_page.dart` - Book a listing with time slots

## Adding Routes

Add these routes to `lib/utils/app_router.dart`:

```dart
GoRoute(
  path: '/create-listing',
  builder: (context, state) => const CreateListingPage(),
),
GoRoute(
  path: '/listings',
  builder: (context, state) => const ListingsBrowsePage(),
),
GoRoute(
  path: '/listing/:id',
  builder: (context, state) {
    return ListingDetailPage(
      listingId: state.pathParameters['id']!,
    );
  },
),
GoRoute(
  path: '/book-listing/:listingId/:professionalId',
  builder: (context, state) {
    return BookListingPage(
      listingId: state.pathParameters['listingId']!,
      professionalId: state.pathParameters['professionalId']!,
    );
  },
),
```

## Update Navigation

Add "Create Listing" button to `my_professional_services_page.dart`:

```dart
ElevatedButton.icon(
  onPressed: () => context.go('/create-listing'),
  icon: const Icon(Icons.add),
  label: const Text('Create Listing'),
),
```

Add "Browse Services" link to navigation bar or home page.

## Key Features

### 1. Price Types
- **Hourly**: Price per hour (e.g., $75/hour)
- **Fixed**: Fixed price for a service (e.g., $150 for 2-hour consultation)

### 2. Availability Integration
- Listings use the same availability system
- When booking, users see only available time slots
- Booked slots are automatically excluded

### 3. Category Filtering
- Users can filter listings by category
- Same categories as advice requests

## Example: Electrician Creates Listing

```dart
// Professional creates listing
final listing = ServiceListingModel(
  id: '',
  professionalId: professionalId,
  title: 'Electrical Safety Inspection',
  description: 'Complete electrical safety inspection for your home...',
  category: 'Electrical',
  price: 150.0,
  priceType: PriceType.fixed,
  duration: 120, // 2 hours
  location: 'New York, NY',
  status: ServiceListingStatus.active,
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
);

await ref.read(createListingProvider(listing).future);
```

## Example: User Books Listing

1. User browses listings
2. Clicks on "Electrical Safety Inspection"
3. Clicks "Book Now"
4. Selects available time slot (e.g., Dec 15, 2024, 10:00-12:00)
5. Confirms booking
6. Booking is created and slot is removed from availability

## Testing Checklist

- [ ] Professional can create listing
- [ ] Professional can edit listing
- [ ] Professional can delete listing
- [ ] Users can browse listings
- [ ] Users can filter by category
- [ ] Users can view listing details
- [ ] Users can book listing with available slots
- [ ] Booked slots disappear from availability
- [ ] Price calculation works (hourly vs fixed)

## Next Steps

1. **Add Photos**: Implement photo upload for listings
2. **Reviews**: Add review system for completed bookings
3. **Search**: Add search functionality for listings
4. **Favorites**: Allow users to save favorite listings
5. **Notifications**: Notify professionals when listing is booked


