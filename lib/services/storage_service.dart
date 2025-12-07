import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

/// Service for managing file uploads to Supabase Storage
class StorageService {
  /// Upload a photo
  Future<String?> uploadPhoto({
    required Uint8List fileBytes,
    required String fileName,
    required String bucket,
    String? folder,
  }) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return null;
    
    try {
      final path = folder != null ? '$folder/$fileName' : fileName;

      await _supabase.storage.from(bucket).uploadBinary(
            path,
            fileBytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      final url = _supabase.storage.from(bucket).getPublicUrl(path);

      return url;
    } catch (e) {
      return null;
    }
  }

  /// Upload profile picture
  Future<String?> uploadProfilePicture({
    required Uint8List fileBytes,
    required String userId,
  }) async {
    final fileName = 'profile_$userId.jpg';
    return uploadPhoto(
      fileBytes: fileBytes,
      fileName: fileName,
      bucket: 'avatars',
      folder: userId,
    );
  }

  /// Upload request photo
  Future<String?> uploadRequestPhoto({
    required Uint8List fileBytes,
    required String requestId,
    required String fileName,
  }) async {
    return uploadPhoto(
      fileBytes: fileBytes,
      fileName: fileName,
      bucket: 'request-photos',
      folder: requestId,
    );
  }

  /// Delete a file
  Future<bool> deleteFile({
    required String bucket,
    required String path,
  }) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return false;
    
    try {
      await _supabase.storage.from(bucket).remove([path]);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get public URL for a file
  String getPublicUrl({
    required String bucket,
    required String path,
  }) {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return '';
    
    return _supabase.storage.from(bucket).getPublicUrl(path);
  }
}

