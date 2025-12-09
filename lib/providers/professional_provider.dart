import 'package:flutter/foundation.dart';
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

// Use a simpler approach with a string key for better stability
final professionalsProvider = FutureProvider.family<List<ProfessionalModel>, String>((ref, filterKey) async {
  try {
    debugPrint('Loading professionals with filterKey: $filterKey');
    final mockService = ref.read(mockDataServiceProvider);
    // Parse filter key: "category:Electrical" or "all"
    String? category;
    if (filterKey != 'all' && filterKey.startsWith('category:')) {
      category = filterKey.substring('category:'.length);
    }
    
    debugPrint('Calling getProfessionals with category: $category');
    final result = await mockService.getProfessionals(
      category: category,
      maxHourlyRate: null,
      minRating: null,
      location: null,
      limit: 50,
    );
    debugPrint('Loaded ${result.length} professionals');
    return result;
  } catch (e, stackTrace) {
    // Log error and return empty list instead of crashing
    debugPrint('Error loading professionals: $e');
    debugPrint('Stack trace: $stackTrace');
    return [];
  }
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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProfessionalFilters &&
        other.category == category &&
        other.maxHourlyRate == maxHourlyRate &&
        other.minRating == minRating &&
        other.location == location &&
        other.limit == limit;
  }

  @override
  int get hashCode {
    return Object.hash(category, maxHourlyRate, minRating, location, limit);
  }
}

// State provider to persist selected category filter for professionals page
final selectedProfessionalCategoryProvider = StateProvider<String?>((ref) => null);

