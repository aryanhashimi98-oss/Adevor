# Adevor Architecture

This document describes the architecture and structure of the Adevor Flutter Web application.

## Architecture Pattern

The application follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── models/          # Data models (entities)
├── services/        # Business logic & API calls
├── providers/       # State management (Riverpod)
├── ui/
│   ├── pages/      # Screen/page widgets
│   └── widgets/    # Reusable UI components
├── utils/          # Utilities, config, theme, router
└── main.dart       # App entry point
```

## Layer Responsibilities

### Models (`lib/models/`)
- Define data structures
- Handle JSON serialization/deserialization
- Use `json_annotation` for code generation

**Models:**
- `user_model.dart` - User profiles
- `advice_request_model.dart` - Renovation requests
- `professional_model.dart` - Professional profiles
- `booking_model.dart` - Consultation bookings
- `chat_model.dart` - Chat conversations
- `message_model.dart` - Chat messages

### Services (`lib/services/`)
- Handle all Supabase interactions
- Contain business logic
- Provide clean APIs for data operations

**Services:**
- `supabase_service.dart` - Supabase client initialization
- `auth_service.dart` - Authentication (email, Google OAuth)
- `user_service.dart` - User profile management
- `request_service.dart` - Advice request CRUD
- `professional_service.dart` - Professional profile management
- `booking_service.dart` - Booking management
- `chat_service.dart` - Chat and messaging
- `storage_service.dart` - File uploads to Supabase Storage

### Providers (`lib/providers/`)
- Riverpod providers for state management
- Expose reactive state to UI
- Handle async data loading

**Providers:**
- `auth_provider.dart` - Authentication state
- `request_provider.dart` - Request data
- `professional_provider.dart` - Professional data
- `booking_provider.dart` - Booking data
- `chat_provider.dart` - Chat data
- `storage_provider.dart` - Storage service

### UI Layer

#### Pages (`lib/ui/pages/`)
- Full screen widgets
- Compose widgets and providers
- Handle navigation

**Public Pages:**
- `landing_page.dart` - Homepage
- `login_page.dart` - Authentication

**User Pages:**
- `home_page.dart` - Main feed
- `post_request_page.dart` - Create request
- `request_details_page.dart` - View request
- `my_requests_page.dart` - User's requests
- `profile_settings_page.dart` - Edit profile

**Professional Pages:**
- `professionals_list_page.dart` - Browse professionals
- `professional_profile_page.dart` - View professional
- `booking_flow_page.dart` - Book consultation
- `my_professional_services_page.dart` - Manage professional profile

**Chat Pages:**
- `inbox_page.dart` - Chat list
- `chat_page.dart` - Conversation view

#### Widgets (`lib/ui/widgets/`)
- Reusable UI components
- Stateless when possible
- Follow Material 3 design

**Widgets:**
- `navigation_bar.dart` - Top navigation
- `search_bar.dart` - Search input
- `request_card.dart` - Request display card
- `professional_card.dart` - Professional display card
- `message_bubble.dart` - Chat message bubble

### Utils (`lib/utils/`)
- Application configuration
- Theme definitions
- Routing setup
- Constants

**Files:**
- `config.dart` - Supabase configuration
- `theme.dart` - Material 3 theme
- `app_router.dart` - GoRouter configuration
- `constants.dart` - App constants

## State Management

Uses **Riverpod** for state management:
- Providers for services
- FutureProvider for async data
- StreamProvider for realtime data
- ConsumerWidget for reactive UI

## Data Flow

1. **User Action** → UI triggers provider method
2. **Provider** → Calls service method
3. **Service** → Interacts with Supabase
4. **Supabase** → Returns data/updates
5. **Service** → Returns model
6. **Provider** → Updates state
7. **UI** → Reactively rebuilds

## Navigation

Uses **GoRouter** for navigation:
- Declarative routing
- Route guards (authentication)
- Deep linking support

## Styling

- **Material 3** design system
- **Google Fonts** (Inter)
- Responsive layout
- Custom theme colors

## Database

**Supabase PostgreSQL** with:
- Row Level Security (RLS)
- Realtime subscriptions
- Storage buckets
- Edge Functions (if needed)

## Key Features

1. **Authentication** - Supabase Auth with email/password and Google OAuth
2. **Requests** - Create, view, edit renovation advice requests
3. **Professionals** - Browse and filter professionals
4. **Bookings** - Schedule consultations
5. **Chat** - Realtime messaging between users
6. **Storage** - Photo uploads for requests and profiles

## Best Practices

- ✅ Clean separation of concerns
- ✅ Type-safe models
- ✅ Error handling
- ✅ Loading states
- ✅ Responsive design
- ✅ Code generation for models
- ✅ Reusable components
- ✅ Consistent naming conventions

