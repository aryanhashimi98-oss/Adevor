import '../models/professional_model.dart';
import 'supabase_service.dart';

/// Service for managing professional profiles
class ProfessionalService {
  /// Create or update professional profile
  Future<ProfessionalModel> upsertProfessional(
      ProfessionalModel professional) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');
    
    final response = await _supabase
        .from('professionals')
        .upsert(professional.toJson())
        .select()
        .single();

    return ProfessionalModel.fromJson(response);
  }

  /// Get professional by user ID
  Future<ProfessionalModel?> getProfessionalByUserId(String userId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return null;
    
    try {
      final response = await _supabase
          .from('professionals')
          .select()
          .eq('user_id', userId)
          .single();

      return ProfessionalModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Get professional by ID
  Future<ProfessionalModel?> getProfessionalById(String professionalId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return null;
    
    try {
      final response = await _supabase
          .from('professionals')
          .select()
          .eq('id', professionalId)
          .single();

      return ProfessionalModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Get all professionals with filters
  Future<List<ProfessionalModel>> getProfessionals({
    String? category,
    double? maxHourlyRate,
    double? minRating,
    String? location,
    int limit = 50,
  }) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];
    
    try {
      var query = _supabase.from('professionals').select();

      if (category != null) {
        query = query.contains('categories', [category]);
      }

      if (maxHourlyRate != null) {
        query = query.lte('hourly_rate', maxHourlyRate);
      }

      if (location != null) {
        query = query.ilike('location', '%$location%');
      }

      final response = await query.limit(limit);

      var professionals = (response as List)
          .map((json) => ProfessionalModel.fromJson(json))
          .toList();

      // Filter by rating if needed (requires joining with users table)
      if (minRating != null) {
        // This would require a join or separate query
        // For now, we'll return all and filter client-side if needed
      }

      return professionals;
    } catch (e) {
      return [];
    }
  }

  /// Delete professional profile
  Future<void> deleteProfessional(String professionalId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return;
    
    await _supabase.from('professionals').delete().eq('id', professionalId);
  }
}

