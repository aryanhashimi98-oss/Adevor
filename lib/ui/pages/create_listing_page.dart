import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/professional_provider.dart';
import '../../providers/service_listing_provider.dart';
import '../../models/service_listing_model.dart';
import '../../utils/constants.dart';
import '../widgets/navigation_bar.dart';

/// Page for professionals to create service listings
class CreateListingPage extends ConsumerStatefulWidget {
  final String? listingId; // If provided, edit mode

  const CreateListingPage({super.key, this.listingId});

  @override
  ConsumerState<CreateListingPage> createState() => _CreateListingPageState();
}

class _CreateListingPageState extends ConsumerState<CreateListingPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  
  String? _selectedCategory;
  PriceType _priceType = PriceType.hourly;
  double _price = 50.0;
  int? _duration; // For fixed price services
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.listingId != null) {
      // Load existing listing for editing
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadListing();
      });
    }
  }

  Future<void> _loadListing() async {
    if (widget.listingId == null) return;
    
    final listingAsync = ref.read(listingProvider(widget.listingId!));
    listingAsync.whenData((listing) {
      if (listing != null && mounted) {
        setState(() {
          _titleController.text = listing.title;
          _descriptionController.text = listing.description;
          _selectedCategory = listing.category;
          _priceType = listing.priceType;
          _price = listing.price;
          _duration = listing.duration;
          _locationController.text = listing.location ?? '';
        });
      }
    });
    
    // Also watch for changes
    ref.listen(listingProvider(widget.listingId!), (previous, next) {
      next.whenData((listing) {
        if (listing != null && mounted) {
          setState(() {
            _titleController.text = listing.title;
            _descriptionController.text = listing.description;
            _selectedCategory = listing.category;
            _priceType = listing.priceType;
            _price = listing.price;
            _duration = listing.duration;
            _locationController.text = listing.location ?? '';
          });
        }
      });
    });
  }

  Future<void> _submitListing() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    final currentUser = ref.read(currentUserProvider).valueOrNull;
    if (currentUser == null) {
      if (mounted) context.go('/login');
      return;
    }

    final professionalAsync = ref.read(professionalByUserIdProvider(currentUser.id));
    final professional = professionalAsync.valueOrNull;
    
    if (professional == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please create a professional profile first')),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Get existing listing if editing
      ServiceListingModel? existingListing;
      if (widget.listingId != null) {
        final existingAsync = ref.read(listingProvider(widget.listingId!));
        existingListing = existingAsync.valueOrNull;
      }

      final listing = ServiceListingModel(
        id: widget.listingId ?? '',
        professionalId: professional.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory!,
        price: _price,
        priceType: _priceType,
        duration: _priceType == PriceType.fixed ? _duration : null,
        location: _locationController.text.trim().isEmpty 
            ? null 
            : _locationController.text.trim(),
        photos: existingListing?.photos,
        status: existingListing?.status ?? ServiceListingStatus.active,
        createdAt: existingListing?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.listingId != null) {
        await ref.read(updateListingProvider(listing).future);
      } else {
        await ref.read(createListingProvider(listing).future);
      }

      // Invalidate providers to refresh UI
      ref.invalidate(professionalListingsProvider(professional.id));
      ref.invalidate(activeListingsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.listingId != null 
                ? 'Listing updated successfully' 
                : 'Listing created successfully'),
          ),
        );
        context.pop();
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
  }

  @override
  Widget build(BuildContext context) {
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
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.listingId != null 
                              ? 'Edit Listing' 
                              : 'Create Service Listing',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 24),
                        // Title
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Title',
                            hintText: 'e.g., Electrical Consultation',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a title';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Category
                        Text(
                          'Category',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppConstants.categories.map((category) {
                            final isSelected = _selectedCategory == category;
                            return FilterChip(
                              label: Text(category),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedCategory = selected ? category : null;
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        // Description
                        TextFormField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            hintText: 'Describe your service...',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 6,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a description';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Price Type
                        Text(
                          'Pricing',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<PriceType>(
                          segments: const [
                            ButtonSegment(
                              value: PriceType.hourly,
                              label: Text('Hourly'),
                            ),
                            ButtonSegment(
                              value: PriceType.fixed,
                              label: Text('Fixed Price'),
                            ),
                          ],
                          selected: {_priceType},
                          onSelectionChanged: (Set<PriceType> newSelection) {
                            setState(() {
                              _priceType = newSelection.first;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        // Price
                        Text(
                          _priceType == PriceType.hourly 
                              ? 'Hourly Rate' 
                              : 'Fixed Price',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Slider(
                          value: _price,
                          min: 20,
                          max: 500,
                          divisions: 96,
                          label: '\$${_price.toStringAsFixed(0)}',
                          onChanged: (value) {
                            setState(() => _price = value);
                          },
                        ),
                        Text(
                          '\$${_price.toStringAsFixed(0)}${_priceType == PriceType.hourly ? '/hour' : ''}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (_priceType == PriceType.fixed) ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            decoration: const InputDecoration(
                              labelText: 'Duration (minutes)',
                              hintText: 'e.g., 60',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              _duration = int.tryParse(value);
                            },
                          ),
                        ],
                        const SizedBox(height: 16),
                        // Location
                        TextFormField(
                          controller: _locationController,
                          decoration: const InputDecoration(
                            labelText: 'Location (optional)',
                            hintText: 'e.g., New York, NY',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submitListing,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Text(widget.listingId != null 
                                    ? 'Update Listing' 
                                    : 'Create Listing'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

