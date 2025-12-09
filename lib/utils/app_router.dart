import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../ui/pages/landing_page.dart';
import '../ui/pages/login_page.dart';
import '../ui/pages/home_page.dart';
import '../ui/pages/post_request_page.dart';
import '../ui/pages/request_details_page.dart';
import '../ui/pages/professionals_list_page.dart';
import '../ui/pages/professional_profile_page.dart';
import '../ui/pages/booking_flow_page.dart';
import '../ui/pages/inbox_page.dart';
import '../ui/pages/chat_page.dart';
import '../ui/pages/my_requests_page.dart';
import '../ui/pages/my_professional_services_page.dart';
import '../ui/pages/profile_settings_page.dart';
import '../ui/pages/advice_requests_page.dart';
import '../ui/pages/listings_browse_page.dart';
import '../ui/pages/listing_detail_page.dart';
import '../ui/pages/book_listing_page.dart';
import '../ui/pages/create_listing_page.dart';
import '../ui/pages/my_listings_page.dart';
import '../ui/pages/availability_management_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Create router with error handling
  try {
    return GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        // Safely check auth state in redirect, defaulting to false if there's an error
        bool isAuthenticated = false;
        try {
          final authAsync = ref.read(currentUserProvider);
          isAuthenticated = authAsync.valueOrNull != null;
        } catch (e) {
          // If there's an error, default to not authenticated
          isAuthenticated = false;
        }

        final isLoggedIn = isAuthenticated;
        final isLoggingIn = state.matchedLocation == '/login' ||
            state.matchedLocation == '/register';

        // Allow access to landing page, login page, and professionals page without auth
        final publicRoutes = ['/', '/login', '/professionals'];
        if (!isLoggedIn && !isLoggingIn && !publicRoutes.contains(state.matchedLocation)) {
          return '/login';
        }

        if (isLoggedIn && isLoggingIn) {
          return '/home';
        }

        return null;
      },
    errorBuilder: (context, state) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Navigation Error'),
              if (state.error != null) Text('${state.error}'),
            ],
          ),
        ),
      );
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/post-request',
        builder: (context, state) => const PostRequestPage(),
      ),
      GoRoute(
        path: '/request/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return RequestDetailsPage(requestId: id);
        },
      ),
      GoRoute(
        path: '/professionals',
        builder: (context, state) => const ProfessionalsListPage(),
      ),
      GoRoute(
        path: '/professional/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ProfessionalProfilePage(professionalId: id);
        },
      ),
      GoRoute(
        path: '/booking/:requestId/:professionalId',
        builder: (context, state) {
          final requestId = state.pathParameters['requestId']!;
          final professionalId = state.pathParameters['professionalId']!;
          return BookingFlowPage(
            requestId: requestId,
            professionalId: professionalId,
          );
        },
      ),
      GoRoute(
        path: '/inbox',
        builder: (context, state) => const InboxPage(),
      ),
      GoRoute(
        path: '/chat/:chatId',
        builder: (context, state) {
          final chatId = state.pathParameters['chatId']!;
          return ChatPage(chatId: chatId);
        },
      ),
      GoRoute(
        path: '/my-requests',
        builder: (context, state) => const MyRequestsPage(),
      ),
      GoRoute(
        path: '/my-professional-services',
        builder: (context, state) => const MyProfessionalServicesPage(),
      ),
      GoRoute(
        path: '/profile-settings',
        builder: (context, state) => const ProfileSettingsPage(),
      ),
      GoRoute(
        path: '/advice-requests',
        builder: (context, state) => const AdviceRequestsPage(),
      ),
      GoRoute(
        path: '/listings',
        builder: (context, state) => const ListingsBrowsePage(),
      ),
      GoRoute(
        path: '/listing/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ListingDetailPage(listingId: id);
        },
      ),
      GoRoute(
        path: '/book-listing/:listingId/:professionalId',
        builder: (context, state) {
          final listingId = state.pathParameters['listingId']!;
          final professionalId = state.pathParameters['professionalId']!;
          return BookListingPage(
            listingId: listingId,
            professionalId: professionalId,
          );
        },
      ),
      GoRoute(
        path: '/create-listing',
        builder: (context, state) => const CreateListingPage(),
      ),
      GoRoute(
        path: '/create-listing/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return CreateListingPage(listingId: id);
        },
      ),
      GoRoute(
        path: '/my-listings',
        builder: (context, state) => const MyListingsPage(),
      ),
      GoRoute(
        path: '/availability',
        builder: (context, state) => const AvailabilityManagementPage(),
      ),
    ],
    );
  } catch (e) {
    // If router creation fails, return a minimal router that just shows landing page
    return GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const LandingPage(),
        ),
      ],
    );
  }
});

