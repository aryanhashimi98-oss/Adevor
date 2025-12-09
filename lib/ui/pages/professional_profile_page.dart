import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/professional_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/service_listing_provider.dart';
import '../widgets/navigation_bar.dart';

/// Professional profile page
class ProfessionalProfilePage extends ConsumerWidget {
  final String professionalId;

  const ProfessionalProfilePage({
    super.key,
    required this.professionalId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final professionalAsync = ref.watch(professionalByIdProvider(professionalId));
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      body: Column(
        children: [
          const AppNavigationBar(),
          Expanded(
            child: professionalAsync.when(
              data: (professional) {
                if (professional == null) {
                  return const Center(child: Text('Professional not found'));
                }
                return FutureBuilder(
                  future: ref.read(userServiceProvider).getUserById(professional.userId),
                  builder: (context, userSnapshot) {
                    final user = userSnapshot.data;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 800),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundImage: user?.avatarUrl != null
                                      ? NetworkImage(user!.avatarUrl!)
                                      : null,
                                  child: user?.avatarUrl == null
                                      ? Text(
                                          user?.fullName?.substring(0, 1).toUpperCase() ?? '?',
                                          style: Theme.of(context).textTheme.headlineMedium,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 24),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user?.fullName ?? 'Professional',
                                        style: Theme.of(context).textTheme.headlineMedium,
                                      ),
                                      if (user?.location != null) ...[
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on, size: 18),
                                            const SizedBox(width: 4),
                                            Text(user!.location!),
                                          ],
                                        ),
                                      ],
                                      if (user?.rating != null) ...[
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.star, color: Colors.amber),
                                            const SizedBox(width: 4),
                                            Text(
                                              user!.rating!.toStringAsFixed(1),
                                              style: Theme.of(context).textTheme.titleLarge,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (currentUser != null && currentUser.id != professional.userId) ...[
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      // Contact Advisor - create or fetch chat
                                      try {
                                        final chatService = ref.read(chatServiceProvider);
                                        final chat = await chatService.getOrCreateChat(
                                          user1Id: currentUser.id,
                                          user2Id: professional.userId,
                                        );
                                        if (context.mounted) {
                                          context.go('/chat/${chat.id}');
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Error: $e')),
                                          );
                                        }
                                      }
                                    },
                                    icon: const Icon(Icons.message),
                                    label: const Text('Contact Advisor'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(context).colorScheme.primary,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      // Navigate to browse listings page
                                      context.go('/listings');
                                    },
                                    icon: const Icon(Icons.calendar_today),
                                    label: const Text('View Services'),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 32),
                            Text(
                              'Rate',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '\$${professional.hourlyRate.toStringAsFixed(0)}/hour',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Categories',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: professional.categories.map((cat) {
                                return Chip(label: Text(cat));
                              }).toList(),
                            ),
                            if (professional.description != null) ...[
                              const SizedBox(height: 24),
                              Text(
                                'About',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                professional.description!,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                            if (user?.bio != null) ...[
                              const SizedBox(height: 24),
                              Text(
                                'Bio',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                user!.bio!,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                            // Service Listings Section
                            const SizedBox(height: 32),
                            Text(
                              'Services',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 16),
                            ref.watch(professionalListingsProvider(professional.id)).when(
                              data: (listings) {
                                if (listings.isEmpty) {
                                  return Text(
                                    'No services available yet',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: Colors.grey.shade600,
                                        ),
                                  );
                                }
                                return Column(
                                  children: listings.map((listing) {
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      child: ListTile(
                                        title: Text(listing.title),
                                        subtitle: Text(listing.description),
                                        trailing: Text(
                                          listing.formattedPrice,
                                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                color: Theme.of(context).colorScheme.primary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        onTap: () {
                                          context.go('/listing/${listing.id}');
                                        },
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                              loading: () => const Center(child: CircularProgressIndicator()),
                              error: (error, stack) => Text('Error loading services: $error'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }
}

