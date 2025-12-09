import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/service_listing_service.dart';
import '../models/service_listing_model.dart';

final serviceListingServiceProvider = Provider<ServiceListingService>((ref) {
  return ServiceListingService();
});

/// Provider for active service listings
final activeListingsProvider = FutureProvider.family<List<ServiceListingModel>, ListingFilters>((ref, filters) {
  final service = ref.read(serviceListingServiceProvider);
  return service.getActiveListings(
    category: filters.category,
    location: filters.location,
    maxPrice: filters.maxPrice,
    priceType: filters.priceType,
    limit: filters.limit,
  );
});

/// Provider for a single listing
final listingProvider = FutureProvider.family<ServiceListingModel?, String>((ref, listingId) {
  final service = ref.read(serviceListingServiceProvider);
  return service.getListingById(listingId);
});

/// Provider for professional's listings
final professionalListingsProvider = FutureProvider.family<List<ServiceListingModel>, String>((ref, professionalId) {
  final service = ref.read(serviceListingServiceProvider);
  return service.getProfessionalListings(professionalId);
});

/// Provider for creating a listing
final createListingProvider = FutureProvider.family<ServiceListingModel, ServiceListingModel>((ref, listing) async {
  final service = ref.read(serviceListingServiceProvider);
  final created = await service.createListing(listing);
  
  // Invalidate related providers to refresh UI
  ref.invalidate(professionalListingsProvider(listing.professionalId));
  ref.invalidate(activeListingsProvider);
  
  return created;
});

/// Provider for updating a listing
final updateListingProvider = FutureProvider.family<ServiceListingModel, ServiceListingModel>((ref, listing) async {
  final service = ref.read(serviceListingServiceProvider);
  final updated = await service.updateListing(listing);
  
  // Invalidate related providers to refresh UI
  ref.invalidate(listingProvider(listing.id));
  ref.invalidate(professionalListingsProvider(listing.professionalId));
  ref.invalidate(activeListingsProvider);
  
  return updated;
});

/// Provider for deleting a listing
final deleteListingProvider = FutureProvider.family<void, String>((ref, listingId) async {
  final service = ref.read(serviceListingServiceProvider);
  
  // Get listing first to know which professional to invalidate
  final listing = await ref.read(listingProvider(listingId).future);
  final professionalId = listing?.professionalId;
  
  await service.deleteListing(listingId);
  
  // Invalidate related providers to refresh UI
  ref.invalidate(listingProvider(listingId));
  if (professionalId != null) {
    ref.invalidate(professionalListingsProvider(professionalId));
  }
  ref.invalidate(activeListingsProvider);
});

/// Filters for listing queries
class ListingFilters {
  final String? category;
  final String? location;
  final double? maxPrice;
  final PriceType? priceType;
  final int limit;

  ListingFilters({
    this.category,
    this.location,
    this.maxPrice,
    this.priceType,
    this.limit = 50,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ListingFilters &&
        other.category == category &&
        other.location == location &&
        other.maxPrice == maxPrice &&
        other.priceType == priceType &&
        other.limit == limit;
  }

  @override
  int get hashCode {
    return Object.hash(category, location, maxPrice, priceType, limit);
  }
}


