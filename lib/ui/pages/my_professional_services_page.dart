import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/professional_provider.dart';
import '../../models/professional_model.dart';
import '../../utils/constants.dart';
import '../widgets/navigation_bar.dart';

/// My professional services page
class MyProfessionalServicesPage extends ConsumerStatefulWidget {
  const MyProfessionalServicesPage({super.key});

  @override
  ConsumerState<MyProfessionalServicesPage> createState() =>
      _MyProfessionalServicesPageState();
}

class _MyProfessionalServicesPageState
    extends ConsumerState<MyProfessionalServicesPage> {
  bool _isProfessional = false;
  List<String> _categories = [];
  final _descriptionController = TextEditingController();
  double _hourlyRate = 50.0;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please login')),
      );
    }

    final professionalAsync =
        ref.watch(professionalByUserIdProvider(currentUser.id));

    return Scaffold(
      body: Column(
        children: [
          const AppNavigationBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: professionalAsync.when(
                  data: (professional) {
                    if (professional != null) {
                      _isProfessional = true;
                      _categories = professional.categories;
                      _descriptionController.text = professional.description ?? '';
                      _hourlyRate = professional.hourlyRate;
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Professional Services',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 24),
                        SwitchListTile(
                          title: const Text('Enable Professional Mode'),
                          value: _isProfessional,
                          onChanged: (value) {
                            setState(() => _isProfessional = value);
                          },
                        ),
                        if (_isProfessional) ...[
                          const SizedBox(height: 24),
                          Text(
                            'Categories',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: AppConstants.categories.map((category) {
                              final isSelected = _categories.contains(category);
                              return FilterChip(
                                label: Text(category),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    if (selected) {
                                      _categories.add(category);
                                    } else {
                                      _categories.remove(category);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            controller: _descriptionController,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              hintText: 'Describe your services...',
                            ),
                            maxLines: 6,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Hourly Rate',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Slider(
                            value: _hourlyRate,
                            min: 20,
                            max: 200,
                            divisions: 36,
                            label: '\$${_hourlyRate.toStringAsFixed(0)}/hour',
                            onChanged: (value) {
                              setState(() => _hourlyRate = value);
                            },
                          ),
                          Text(
                            '\$${_hourlyRate.toStringAsFixed(0)}/hour',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                if (_categories.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please select at least one category'),
                                    ),
                                  );
                                  return;
                                }

                                try {
                                  final professionalService =
                                      ref.read(professionalServiceProvider);
                                  final existingProfessional = professional;
                                  final newProfessional = ProfessionalModel(
                                    id: existingProfessional?.id ?? '',
                                    userId: currentUser.id,
                                    categories: _categories,
                                    description: _descriptionController.text.trim().isEmpty
                                        ? null
                                        : _descriptionController.text.trim(),
                                    hourlyRate: _hourlyRate,
                                    availabilityJson: null,
                                    createdAt: existingProfessional?.createdAt ?? DateTime.now(),
                                  );

                                  await professionalService.upsertProfessional(newProfessional);

                                  // Update user is_professional status
                                  final userService = ref.read(userServiceProvider);
                                  await userService.updateUser(
                                    userId: currentUser.id,
                                    isProfessional: _isProfessional,
                                  );

                                  // Invalidate providers to refresh
                                  ref.invalidate(professionalByUserIdProvider(currentUser.id));
                                  ref.invalidate(currentUserProvider);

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
                                }
                              },
                              child: const Text('Save Changes'),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Navigation to other professional features
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => context.go('/my-listings'),
                                  icon: const Icon(Icons.list_alt),
                                  label: const Text('My Listings'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => context.go('/availability'),
                                  icon: const Icon(Icons.calendar_today),
                                  label: const Text('Availability'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(child: Text('Error: $error')),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

