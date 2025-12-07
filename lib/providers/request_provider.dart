import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/request_service.dart';
import '../services/mock_data_service.dart';
import '../models/advice_request_model.dart';

final requestServiceProvider = Provider<RequestService>((ref) {
  return RequestService();
});

final mockDataServiceProvider = Provider<MockDataService>((ref) {
  return MockDataService();
});

final openRequestsProvider = FutureProvider.family<List<AdviceRequestModel>, String?>((ref, category) {
  final mockService = ref.read(mockDataServiceProvider);
  return mockService.getOpenRequests(category: category);
});

final userRequestsProvider = FutureProvider.family<List<AdviceRequestModel>, String>((ref, userId) {
  final mockService = ref.read(mockDataServiceProvider);
  return Future.value(mockService.getRequestsByUserId(userId));
});

final requestProvider = FutureProvider.family<AdviceRequestModel?, String>((ref, requestId) {
  final mockService = ref.read(mockDataServiceProvider);
  return mockService.getRequestByIdAsync(requestId);
});

final requestsStreamProvider = StreamProvider.family<List<AdviceRequestModel>, String?>((ref, userId) {
  final mockService = ref.read(mockDataServiceProvider);
  if (userId != null) {
    return Stream.value(mockService.getRequestsByUserId(userId));
  }
  return Stream.value(mockService.mockRequests);
});

// State provider to persist selected category filter across navigation
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

