import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/professional_provider.dart';
import '../../providers/service_listing_provider.dart';
import '../../models/service_listing_model.dart';
import '../widgets/navigation_bar.dart';

/// Page for professionals to manage their listings
class MyListingsPage extends ConsumerWidget {
  const MyListingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in')),
      );
    }

    final professionalAsync = ref.watch(professionalByUserIdProvider(currentUser.id));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          const AppNavigationBar(),
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'My Listings',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => context.go('/create-listing'),
                            icon: const Icon(Icons.add),
                            label: const Text('Create Listing'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      professionalAsync.when(
                        data: (professional) {
                          if (professional == null) {
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  children: [
                                    const Icon(Icons.person_off, size: 64, color: Colors.grey),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Create Professional Profile',
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'You need to create a professional profile before creating listings.',
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          final listingsAsync = ref.watch(
                            professionalListingsProvider(professional.id),
                          );

                          return listingsAsync.when(
                            data: (listings) {
                              if (listings.isEmpty) {
                                return Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Center(
                                      child: Column(
                                        children: [
                                          const Icon(
                                            Icons.list_alt,
                                            size: 64,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            'No listings yet',
                                            style: Theme.of(context).textTheme.titleLarge,
                                          ),
                                          const SizedBox(height: 8),
                                          const Text('Create your first listing to get started.'),
                                          const SizedBox(height: 24),
                                          ElevatedButton.icon(
                                            onPressed: () => context.go('/create-listing'),
                                            icon: const Icon(Icons.add),
                                            label: const Text('Create Listing'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }

                              return Column(
                                children: listings.map((listing) {
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    child: ListTile(
                                      leading: Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.build,
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                      ),
                                      title: Text(
                                        listing.title,
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(listing.category),
                                          const SizedBox(height: 4),
                                          Text(
                                            listing.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            listing.formattedPrice,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Theme.of(context).colorScheme.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.edit),
                                            onPressed: () {
                                              context.go('/create-listing/${listing.id}');
                                            },
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete, color: Colors.red),
                                            onPressed: () => _deleteListing(
                                              ref,
                                              context,
                                              listing.id,
                                              professional.id,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (error, stack) => Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text('Error: $error'),
                              ),
                            ),
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (error, stack) => Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text('Error: $error'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteListing(
    WidgetRef ref,
    BuildContext context,
    String listingId,
    String professionalId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Listing'),
        content: const Text('Are you sure you want to delete this listing?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(deleteListingProvider(listingId).future);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Listing deleted')),
          );
          ref.invalidate(professionalListingsProvider(professionalId));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      }
    }
  }
}


