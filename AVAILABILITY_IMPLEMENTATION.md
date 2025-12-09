# Availability & Booking System Implementation

This document describes the complete implementation of the dual-role user system with bookable availability slots.

## Overview

The system allows:
- **Regular users** to request advice and book professionals
- **Professionals** to manage their availability and accept bookings
- **Automatic conflict resolution** - booked slots are excluded from available time slots

## Database Schema

### Availability Table

```sql
CREATE TABLE availability (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  professional_id UUID NOT NULL REFERENCES professionals(id) ON DELETE CASCADE,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT check_time_order CHECK (end_time > start_time)
);
```

**Key Features:**
- Prevents overlapping slots via database trigger
- Efficient querying with GIST index on time ranges
- Automatic cleanup when professional is deleted

### Database Functions

1. **`check_availability_overlap()`** - Trigger function that prevents overlapping availability slots
2. **`get_available_slots()`** - Returns available time slots excluding booked times

## Flutter Models

### AvailabilityModel

Located in `lib/models/availability_model.dart`

**Features:**
- JSON serialization with `json_annotation`
- Helper methods:
  - `overlapsWith()` - Check if two slots overlap
  - `overlapsWithTimeRange()` - Check if a time range overlaps
  - `canAccommodateBooking()` - Verify if a booking fits
  - `durationInMinutes` - Get slot duration

## Services

### AvailabilityService

Located in `lib/services/availability_service.dart`

**Key Methods:**
- `createAvailability()` - Create new availability slot (checks for overlaps)
- `getProfessionalAvailability()` - Get all slots for a professional
- `getAvailableSlots()` - Get available slots excluding booked times
- `checkOverlaps()` - Check for overlapping slots
- `updateAvailability()` - Update existing slot
- `deleteAvailability()` - Delete a slot
- `splitAvailabilityForBooking()` - Split slots when booking is made (optional)

### BookingService (Updated)

Located in `lib/services/booking_service.dart`

**Enhanced Methods:**
- `createBooking()` - Now verifies slot availability before creating booking
- Automatically excludes booked times from available slots

## Riverpod Providers

### Availability Providers

Located in `lib/providers/availability_provider.dart`

**Providers:**
- `availabilityServiceProvider` - Service instance
- `professionalAvailabilityProvider` - All slots for a professional
- `availableSlotsProvider` - Available slots (excluding bookings)
- `createAvailabilityProvider` - Create new slot
- `updateAvailabilityProvider` - Update slot
- `deleteAvailabilityProvider` - Delete slot

### Booking Providers (Updated)

Located in `lib/providers/booking_provider.dart`

**New Provider:**
- `createBookingProvider` - Creates booking and invalidates availability cache

## UI Components

### 1. Availability Management Page

**File:** `lib/ui/pages/availability_management_page.dart`

**Features:**
- Add availability slots (date + time range)
- View all availability slots
- Delete availability slots
- Real-time updates via Riverpod

**Usage:**
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const AvailabilityManagementPage(),
  ),
);
```

### 2. Booking with Availability Page

**File:** `lib/ui/pages/booking_with_availability_page.dart`

**Features:**
- Select date range to view available slots
- View available time slots grouped by date
- Select a time slot
- Confirm booking (automatically excludes slot from availability)

**Usage:**
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BookingWithAvailabilityPage(
      professionalId: professionalId,
      requestId: requestId,
    ),
  ),
);
```

## How It Works

### 1. Professional Sets Availability

1. Professional navigates to Availability Management page
2. Selects date and time range (e.g., Dec 15, 2024, 10:00 - 16:00)
3. System checks for overlaps with existing slots
4. If valid, slot is created and stored in `availability` table

### 2. User Books Professional

1. User navigates to booking page for a professional
2. System queries `get_available_slots()` function
3. Function returns availability slots excluding:
   - Slots that overlap with existing bookings (status: pending/confirmed)
   - Past time slots
4. User selects an available slot
5. Booking is created
6. Slot is automatically excluded from future queries

### 3. Conflict Resolution

**Approach 1: SQL Filter (Current Implementation)**
- Database function filters out booked times
- Availability slots remain intact
- More efficient, simpler to manage

**Approach 2: Slot Splitting (Optional)**
- When booking is made, availability slot is split
- Remaining time becomes new availability slots
- More complex but provides exact availability

## Database Setup

### Step 1: Run Schema Updates

Run the SQL from `database/availability_schema.sql` in your Supabase SQL Editor:

```sql
-- Copy contents from database/availability_schema.sql
```

Or add to your existing `database/schema.sql` file.

### Step 2: Verify Indexes

Ensure indexes are created for performance:
- `idx_availability_professional_id`
- `idx_availability_start_time`
- `idx_availability_end_time`
- `idx_availability_time_range` (GIST index)

### Step 3: Test RLS Policies

Verify Row Level Security policies allow:
- Anyone to view availability (for booking)
- Only professionals to manage their own availability

## Usage Examples

### Add Availability (Professional)

```dart
final availability = AvailabilityModel(
  id: '',
  professionalId: professionalId,
  startTime: DateTime(2024, 12, 15, 10, 0),
  endTime: DateTime(2024, 12, 15, 16, 0),
  createdAt: DateTime.now(),
);

await ref.read(createAvailabilityProvider(availability).future);
```

### Get Available Slots (User)

```dart
final params = AvailableSlotsParams(
  professionalId: professionalId,
  startDate: DateTime.now(),
  endDate: DateTime.now().add(Duration(days: 30)),
);

final slots = await ref.read(availableSlotsProvider(params).future);
```

### Create Booking

```dart
final booking = BookingModel(
  id: '',
  requestId: requestId,
  professionalId: professionalId,
  userId: userId,
  selectedTime: selectedSlot.startTime,
  duration: 60, // minutes
  price: 50.0,
  status: BookingStatus.pending,
  createdAt: DateTime.now(),
);

await ref.read(createBookingProvider(booking).future);
```

## Improvements & Recommendations

### 1. Recurring Availability

Consider adding support for recurring availability patterns:
- Weekly patterns (e.g., "Every Monday 9-5")
- Monthly patterns
- Custom recurrence rules

### 2. Buffer Time

Add buffer time between bookings:
- 15-minute buffer between appointments
- Configurable per professional

### 3. Time Zone Support

Currently uses server timezone. Consider:
- Storing timezone with availability
- Converting to user's local timezone in UI

### 4. Notifications

Add real-time notifications:
- When slot is booked
- Reminders before appointments
- Cancellation notifications

### 5. Calendar Integration

Integrate with external calendars:
- Google Calendar
- Outlook Calendar
- iCal export

## Testing

### Test Cases

1. **Overlap Prevention**
   - Try to create overlapping slots → Should fail
   - Update slot to overlap → Should fail

2. **Booking Availability**
   - Book a slot → Should disappear from available slots
   - Cancel booking → Slot should reappear

3. **Edge Cases**
   - Book exact start time
   - Book exact end time
   - Book spanning multiple slots

## Files Created/Modified

### New Files
- `database/availability_schema.sql`
- `lib/models/availability_model.dart`
- `lib/services/availability_service.dart`
- `lib/providers/availability_provider.dart`
- `lib/ui/pages/availability_management_page.dart`
- `lib/ui/pages/booking_with_availability_page.dart`

### Modified Files
- `database/schema.sql` - Added availability table
- `lib/services/booking_service.dart` - Added availability checking
- `lib/providers/booking_provider.dart` - Added createBookingProvider

## Next Steps

1. **Run Database Migration**
   ```bash
   # In Supabase SQL Editor, run:
   # database/availability_schema.sql
   ```

2. **Generate Model Files**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

3. **Add Routes**
   Add routes to `lib/utils/app_router.dart`:
   ```dart
   GoRoute(
     path: '/availability',
     builder: (context, state) => const AvailabilityManagementPage(),
   ),
   GoRoute(
     path: '/book/:professionalId/:requestId',
     builder: (context, state) {
       return BookingWithAvailabilityPage(
         professionalId: state.pathParameters['professionalId']!,
         requestId: state.pathParameters['requestId']!,
       );
     },
   ),
   ```

4. **Test the Implementation**
   - Create a professional profile
   - Add availability slots
   - Book a slot as a user
   - Verify slot disappears from available slots

## Support

For issues or questions, refer to:
- Supabase documentation: https://supabase.com/docs
- Flutter Riverpod: https://riverpod.dev
- JSON Serialization: https://pub.dev/packages/json_serializable


