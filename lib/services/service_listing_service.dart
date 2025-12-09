import '../models/service_listing_model.dart';
import 'supabase_service.dart';

/// Service for managing professional service listings
class ServiceListingService {
  /// Create a new service listing
  Future<ServiceListingModel> createListing(ServiceListingModel listing) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');

    final response = await _supabase
        .from('service_listings')
        .insert(listing.toJson())
        .select()
        .single();

    return ServiceListingModel.fromJson(response);
  }

  /// Update a service listing
  Future<ServiceListingModel> updateListing(ServiceListingModel listing) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');

    final response = await _supabase
        .from('service_listings')
        .update({
          'title': listing.title,
          'description': listing.description,
          'category': listing.category,
          'price': listing.price,
          'price_type': listing.priceType.name,
          'duration': listing.duration,
          'location': listing.location,
          'photos': listing.photos,
          'status': listing.status.name,
        })
        .eq('id', listing.id)
        .select()
        .single();

    return ServiceListingModel.fromJson(response);
  }

  /// Get listing by ID
  Future<ServiceListingModel?> getListingById(String listingId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return null;

    try {
      final response = await _supabase
          .from('service_listings')
          .select()
          .eq('id', listingId)
          .single();

      return ServiceListingModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Get all listings for a professional
  Future<List<ServiceListingModel>> getProfessionalListings(String professionalId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];

    try {
      final response = await _supabase
          .from('service_listings')
          .select()
          .eq('professional_id', professionalId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ServiceListingModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get all active listings with filters
  Future<List<ServiceListingModel>> getActiveListings({
    String? category,
    String? location,
    double? maxPrice,
    PriceType? priceType,
    int limit = 50,
  }) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];

    try {
      // Start with select, then apply filters
      var query = _supabase
          .from('service_listings')
          .select()
          .eq('status', 'active');

      if (category != null) {
        query = query.eq('category', category);
      }

      if (location != null) {
        query = query.ilike('location', '%$location%');
      }

      if (maxPrice != null) {
        query = query.lte('price', maxPrice);
      }

      if (priceType != null) {
        query = query.eq('price_type', priceType.name);
      }

      final response = await query
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => ServiceListingModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Delete a listing
  Future<void> deleteListing(String listingId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return;

    await _supabase.from('service_listings').delete().eq('id', listingId);
  }

  /// Update listing status
  Future<ServiceListingModel> updateListingStatus(
    String listingId,
    ServiceListingStatus status,
  ) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');

    final response = await _supabase
        .from('service_listings')
        .update({'status': status.name})
        .eq('id', listingId)
        .select()
        .single();

    return ServiceListingModel.fromJson(response);
  }
}


