import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

/// User service for managing user data
class UserService {
  /// Get current user profile
  Future<UserModel?> getCurrentUser() async {
    SupabaseClient _supabase;
    try {
      _supabase = Supabase.instance.client;
    } catch (e) {
      return null;
    }
    
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;

    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    SupabaseClient _supabase;
    try {
      _supabase = Supabase.instance.client;
    } catch (e) {
      return null;
    }
    
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Create or update user profile
  Future<UserModel?> upsertUser(UserModel user) async {
    SupabaseClient _supabase;
    try {
      _supabase = Supabase.instance.client;
    } catch (e) {
      throw StateError('Supabase not initialized');
    }
    
    final response = await _supabase
        .from('users')
        .upsert(user.toJson())
        .select()
        .single();

    return UserModel.fromJson(response);
  }

  /// Update user profile
  Future<UserModel?> updateUser({
    required String userId,
    String? fullName,
    String? avatarUrl,
    String? bio,
    List<String>? skills,
    bool? isProfessional,
    double? hourlyRate,
    String? location,
  }) async {
    SupabaseClient _supabase;
    try {
      _supabase = Supabase.instance.client;
    } catch (e) {
      throw StateError('Supabase not initialized');
    }
    
    final updates = <String, dynamic>{};
    if (fullName != null) updates['full_name'] = fullName;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    if (bio != null) updates['bio'] = bio;
    if (skills != null) updates['skills'] = skills;
    if (isProfessional != null) updates['is_professional'] = isProfessional;
    if (hourlyRate != null) updates['hourly_rate'] = hourlyRate;
    if (location != null) updates['location'] = location;

    final response = await _supabase
        .from('users')
        .update(updates)
        .eq('id', userId)
        .select()
        .single();

    return UserModel.fromJson(response);
  }

  /// Search users by name or email
  Future<List<UserModel>> searchUsers(String query) async {
    SupabaseClient _supabase;
    try {
      _supabase = Supabase.instance.client;
    } catch (e) {
      return [];
    }
    
    try {
      final response = await _supabase
          .from('users')
          .select()
          .or('full_name.ilike.%$query%,email.ilike.%$query%')
          .limit(20);

      return (response as List)
          .map((json) => UserModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
}

