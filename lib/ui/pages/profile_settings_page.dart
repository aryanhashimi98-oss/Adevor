import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/professional_provider.dart';
import '../../models/professional_model.dart';
import '../widgets/navigation_bar.dart';

/// Profile settings page
class ProfileSettingsPage extends ConsumerStatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  ConsumerState<ProfileSettingsPage> createState() =>
      _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends ConsumerState<ProfileSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _locationController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserAsync = ref.watch(currentUserProvider);

    return Scaffold(
      body: Column(
        children: [
          const AppNavigationBar(),
          Expanded(
            child: currentUserAsync.when(
              data: (currentUser) {
                if (currentUser == null) {
                  return const Center(child: Text('Please login'));
                }

                // Initialize controllers with user data
                if (_fullNameController.text.isEmpty) {
                  _fullNameController.text = currentUser.fullName ?? '';
                  _bioController.text = currentUser.bio ?? '';
                  _locationController.text = currentUser.location ?? '';
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Profile Settings',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 32),
                          Center(
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 64,
                                  backgroundImage: currentUser.avatarUrl != null
                                      ? NetworkImage(currentUser.avatarUrl!)
                                      : null,
                                  child: currentUser.avatarUrl == null
                                      ? Text(
                                          currentUser.fullName
                                                  ?.substring(0, 1)
                                                  .toUpperCase() ??
                                              '?',
                                          style: Theme.of(context)
                                              .textTheme
                                              .displaySmall,
                                        )
                                      : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: IconButton(
                                    icon: const Icon(Icons.camera_alt),
                                    onPressed: () {
                                      // TODO: Implement photo upload
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Photo upload coming soon'),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          TextFormField(
                            controller: _fullNameController,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _bioController,
                            decoration: const InputDecoration(
                              labelText: 'Bio',
                              prefixIcon: Icon(Icons.description),
                              hintText: 'Tell us about yourself...',
                            ),
                            maxLines: 4,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _locationController,
                            decoration: const InputDecoration(
                              labelText: 'Location',
                              prefixIcon: Icon(Icons.location_on),
                              hintText: 'City, State',
                            ),
                          ),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : () async {
                                if (!_formKey.currentState!.validate()) return;

                                setState(() => _isLoading = true);

                                try {
                                  final userService = ref.read(userServiceProvider);
                                  await userService.updateUser(
                                    userId: currentUser.id,
                                    fullName: _fullNameController.text.trim(),
                                    bio: _bioController.text.trim().isEmpty
                                        ? null
                                        : _bioController.text.trim(),
                                    location: _locationController.text.trim().isEmpty
                                        ? null
                                        : _locationController.text.trim(),
                                  );

                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Profile updated successfully'),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: ${e.toString()}')),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _isLoading = false);
                                  }
                                }
                              },
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Text('Save Changes'),
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (!currentUser.isProfessional)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.work_outline,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Become an Advisor',
                                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Start offering your professional services and consultations',
                                              style: Theme.of(context).textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: _isLoading ? null : () async {
                                        setState(() => _isLoading = true);
                                        try {
                                          final userService = ref.read(userServiceProvider);
                                          final professionalService = ref.read(professionalServiceProvider);
                                          
                                          // Update user to professional
                                          await userService.updateUser(
                                            userId: currentUser.id,
                                            isProfessional: true,
                                          );
                                          
                                          // Check if professional profile exists, create if not
                                          var existingProfessional = await professionalService.getProfessionalByUserId(currentUser.id);
                                          if (existingProfessional == null) {
                                            // Create a basic professional profile
                                            final newProfessional = ProfessionalModel(
                                              id: '', // Will be generated by database
                                              userId: currentUser.id,
                                              categories: [], // User will add these in the next step
                                              description: null,
                                              hourlyRate: 50.0, // Default rate
                                              availabilityJson: null,
                                              createdAt: DateTime.now(),
                                            );
                                            await professionalService.upsertProfessional(newProfessional);
                                          }
                                          
                                          // Invalidate providers to refresh UI
                                          ref.invalidate(professionalByUserIdProvider(currentUser.id));
                                          ref.invalidate(currentUserProvider);
                                          
                                          if (mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('You are now an advisor! Complete your professional profile.'),
                                              ),
                                            );
                                            context.go('/my-professional-services');
                                          }
                                        } catch (e) {
                                          if (mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Error: ${e.toString()}')),
                                            );
                                          }
                                        } finally {
                                          if (mounted) {
                                            setState(() => _isLoading = false);
                                          }
                                        }
                                      },
                                      icon: const Icon(Icons.person_add),
                                      label: const Text('Become an Advisor'),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            TextButton.icon(
                              onPressed: () => context.go('/my-professional-services'),
                              icon: const Icon(Icons.work),
                              label: const Text('Manage Professional Services'),
                            ),
                        ],
                      ),
                    ),
                  ),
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

