import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/professional_service.dart';
import '../services/mock_data_service.dart';
import '../models/professional_model.dart';

final professionalServiceProvider = Provider<ProfessionalService>((ref) {
  return ProfessionalService();
});

final mockDataServiceProvider = Provider<MockDataService>((ref) {
  return MockDataService();
});

final professionalsProvider = FutureProvider.family<List<ProfessionalModel>, ProfessionalFilters>((ref, filters) {
  final mockService = ref.read(mockDataServiceProvider);
  return mockService.getProfessionals(
    category: filters.category,
    maxHourlyRate: filters.maxHourlyRate,
    minRating: filters.minRating,
    location: filters.location,
    limit: filters.limit,
  );
});

final professionalByUserIdProvider = FutureProvider.family<ProfessionalModel?, String>((ref, userId) {
  final mockService = ref.read(mockDataServiceProvider);
  return mockService.getProfessionalByUserIdAsync(userId);
});

final professionalByIdProvider = FutureProvider.family<ProfessionalModel?, String>((ref, professionalId) {
  final mockService = ref.read(mockDataServiceProvider);
  return mockService.getProfessionalByIdAsync(professionalId);
});

class ProfessionalFilters {
  final String? category;
  final double? maxHourlyRate;
  final double? minRating;
  final String? location;
  final int limit;

  ProfessionalFilters({
    this.category,
    this.maxHourlyRate,
    this.minRating,
    this.location,
    this.limit = 50,
  });
}

// State provider to persist selected category filter for professionals page
final selectedProfessionalCategoryProvider = StateProvider<String?>((ref) => null);

