import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/mock_data_service.dart';
import '../models/user_model.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

final mockDataServiceProvider = Provider<MockDataService>((ref) {
  return MockDataService();
});

final userByIdProvider = FutureProvider.family<UserModel?, String>((ref, userId) {
  final mockService = ref.read(mockDataServiceProvider);
  return mockService.getUserByIdAsync(userId);
});

// Mock current user state - defaults to null (not logged in)
final _mockCurrentUserIdProvider = StateProvider<String?>((ref) => null);

// Stream controller for user changes
final _userStreamControllerProvider = Provider<StreamController<String?>>((ref) {
  final controller = StreamController<String?>.broadcast();
  ref.onDispose(() => controller.close());
  return controller;
});

final currentUserProvider = StreamProvider<UserModel?>((ref) {
  // Use mock data for fast development
  final mockService = ref.read(mockDataServiceProvider);
  final streamController = ref.read(_userStreamControllerProvider);
  
  // Initial value
  final initialUserId = ref.read(_mockCurrentUserIdProvider);
  if (initialUserId != null) {
    streamController.add(initialUserId);
  }
  
  // Listen to state changes and update stream
  ref.listen(_mockCurrentUserIdProvider, (previous, next) {
    streamController.add(next);
  });
  
  // Return stream that maps user IDs to user models
  return streamController.stream.map((userId) {
    if (userId != null) {
      return mockService.getUserById(userId);
    }
    return null;
  });
});

// Helper to set mock user
void setMockUser(WidgetRef ref, String? userId) {
  ref.read(_mockCurrentUserIdProvider.notifier).state = userId;
  // Also add to stream controller immediately
  ref.read(_userStreamControllerProvider).add(userId);
}

final isAuthenticatedProvider = Provider<bool>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  return userAsync.valueOrNull != null;
});

