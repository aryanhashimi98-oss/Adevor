import '../models/advice_request_model.dart';
import 'supabase_service.dart';

/// Service for managing advice requests
class RequestService {
  /// Create a new advice request
  Future<AdviceRequestModel> createRequest(AdviceRequestModel request) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');
    
    final response = await _supabase
        .from('advice_requests')
        .insert(request.toJson())
        .select()
        .single();

    return AdviceRequestModel.fromJson(response);
  }

  /// Get request by ID
  Future<AdviceRequestModel?> getRequestById(String requestId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return null;
    
    try {
      final response = await _supabase
          .from('advice_requests')
          .select()
          .eq('id', requestId)
          .single();

      return AdviceRequestModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Get all requests for a user
  Future<List<AdviceRequestModel>> getUserRequests(String userId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];
    
    try {
      final response = await _supabase
          .from('advice_requests')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => AdviceRequestModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get all open requests
  Future<List<AdviceRequestModel>> getOpenRequests({
    String? category,
    int limit = 50,
  }) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];
    
    try {
      var query = _supabase
          .from('advice_requests')
          .select()
          .eq('status', 'open');

      if (category != null) {
        query = query.eq('category', category);
      }

      final response = await query
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => AdviceRequestModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Update request
  Future<AdviceRequestModel> updateRequest(AdviceRequestModel request) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');
    
    final response = await _supabase
        .from('advice_requests')
        .update(request.toJson())
        .eq('id', request.id)
        .select()
        .single();

    return AdviceRequestModel.fromJson(response);
  }

  /// Delete request
  Future<void> deleteRequest(String requestId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return;
    
    await _supabase.from('advice_requests').delete().eq('id', requestId);
  }

  /// Stream of requests (realtime)
  Stream<List<AdviceRequestModel>> streamRequests({String? userId}) {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return Stream.value([]);
    
    final stream = _supabase
        .from('advice_requests')
        .stream(primaryKey: ['id']);

    return stream.map((data) {
      var requests = (data as List)
          .map((json) => AdviceRequestModel.fromJson(json))
          .toList();

      // Filter by user_id if provided
      if (userId != null) {
        requests = requests.where((r) => r.userId == userId).toList();
      }

      // Sort by created_at
      requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return requests;
    });
  }
}

