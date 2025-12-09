import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/service_listing_provider.dart';
import '../../providers/availability_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/service_listing_model.dart';
import '../../models/booking_model.dart';
import '../../models/availability_model.dart';
import '../widgets/navigation_bar.dart';

/// Page to book a service listing with available time slots
class BookListingPage extends ConsumerStatefulWidget {
  final String listingId;
  final String professionalId;

  const BookListingPage({
    super.key,
    required this.listingId,
    required this.professionalId,
  });

  @override
  ConsumerState<BookListingPage> createState() => _BookListingPageState();
}

class _BookListingPageState extends ConsumerState<BookListingPage> {
  DateTime _selectedStartDate = DateTime.now();
  DateTime _selectedEndDate = DateTime.now().add(const Duration(days: 30));
  AvailabilityModel? _selectedSlot;
  int _duration = 60; // Default 1 hour

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    final listingAsync = ref.watch(listingProvider(widget.listingId));

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in')),
      );
    }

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
                  child: listingAsync.when(
                    data: (listing) {
                      if (listing == null) {
                        return const Center(child: Text('Listing not found'));
                      }

                      // Update duration if listing has fixed duration
                      if (listing.priceType == PriceType.fixed &&
                          listing.duration != null) {
                        _duration = listing.duration!;
                      }

                      final params = AvailableSlotsParams(
                        professionalId: widget.professionalId,
                        startDate: _selectedStartDate,
                        endDate: _selectedEndDate,
                      );

                      final availableSlotsAsync =
                          ref.watch(availableSlotsProvider(params));

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Book: ${listing.title}',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            listing.formattedPrice,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          const SizedBox(height: 24),
                          // Date range selector
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Select Date Range',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () async {
                                            final picked = await showDatePicker(
                                              context: context,
                                              initialDate: _selectedStartDate,
                                              firstDate: DateTime.now(),
                                              lastDate: DateTime.now()
                                                  .add(const Duration(days: 365)),
                                            );
                                            if (picked != null) {
                                              setState(() {
                                                _selectedStartDate = picked;
                                              });
                                            }
                                          },
                                          icon: const Icon(Icons.calendar_today),
                                          label: Text(
                                            DateFormat('MMM dd, yyyy')
                                                .format(_selectedStartDate),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      const Text('to'),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: OutlinedButton.icon(
                                          onPressed: () async {
                                            final picked = await showDatePicker(
                                              context: context,
                                              initialDate: _selectedEndDate,
                                              firstDate: DateTime.now(),
                                              lastDate: DateTime.now()
                                                  .add(const Duration(days: 365)),
                                            );
                                            if (picked != null) {
                                              setState(() {
                                                _selectedEndDate = picked;
                                              });
                                            }
                                          },
                                          icon: const Icon(Icons.calendar_today),
                                          label: Text(
                                            DateFormat('MMM dd, yyyy')
                                                .format(_selectedEndDate),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Available Time Slots',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          availableSlotsAsync.when(
                            data: (slots) {
                              if (slots.isEmpty) {
                                return Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Center(
                                      child: Column(
                                        children: [
                                          const Icon(
                                            Icons.event_busy,
                                            size: 64,
                                            color: Colors.grey,
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            'No available slots',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }

                              // Group slots by date
                              final slotsByDate = <DateTime, List<AvailabilityModel>>{};
                              for (final slot in slots) {
                                final date = DateTime(
                                  slot.startTime.year,
                                  slot.startTime.month,
                                  slot.startTime.day,
                                );
                                slotsByDate.putIfAbsent(date, () => []).add(slot);
                              }

                              return Column(
                                children: slotsByDate.entries.map((entry) {
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    child: ExpansionTile(
                                      title: Text(
                                        DateFormat('EEEE, MMM dd, yyyy')
                                            .format(entry.key),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: entry.value.map((slot) {
                                              final isSelected =
                                                  _selectedSlot?.id == slot.id;
                                              return ChoiceChip(
                                                label: Text(
                                                  '${DateFormat('HH:mm').format(slot.startTime)} - ${DateFormat('HH:mm').format(slot.endTime)}',
                                                ),
                                                selected: isSelected,
                                                onSelected: (selected) {
                                                  setState(() {
                                                    _selectedSlot =
                                                        selected ? slot : null;
                                                  });
                                                },
                                                selectedColor: Theme.of(context)
                                                    .colorScheme
                                                    .primary
                                                    .withOpacity(0.2),
                                                checkmarkColor: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (error, stack) => Card(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text('Error: $error'),
                              ),
                            ),
                          ),
                          if (_selectedSlot != null) ...[
                            const SizedBox(height: 24),
                            Card(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withOpacity(0.1),
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Booking Summary',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 16),
                                    _SummaryRow(
                                      label: 'Service',
                                      value: listing.title,
                                    ),
                                    _SummaryRow(
                                      label: 'Date',
                                      value: DateFormat('EEEE, MMM dd, yyyy')
                                          .format(_selectedSlot!.startTime),
                                    ),
                                    _SummaryRow(
                                      label: 'Time',
                                      value:
                                          '${DateFormat('HH:mm').format(_selectedSlot!.startTime)} - ${DateFormat('HH:mm').format(_selectedSlot!.endTime)}',
                                    ),
                                    if (listing.priceType == PriceType.hourly) ...[
                                      _SummaryRow(
                                        label: 'Duration',
                                        value: '$_duration minutes',
                                      ),
                                    ],
                                    const Divider(),
                                    _SummaryRow(
                                      label: 'Total Price',
                                      value: '\$${listing.calculatePriceForDuration(_duration).toStringAsFixed(2)}',
                                      isBold: true,
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () => _confirmBooking(
                                          currentUser.id,
                                          listing,
                                        ),
                                        child: const Text('Confirm Booking'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    error: (error, stack) => Center(
                      child: Text('Error: $error'),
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

  Future<void> _confirmBooking(
    String userId,
    ServiceListingModel listing,
  ) async {
    if (_selectedSlot == null) return;

    final price = listing.calculatePriceForDuration(_duration);

    final booking = BookingModel(
      id: '', // Will be generated by database
      listingId: widget.listingId, // Link to the listing
      professionalId: widget.professionalId,
      userId: userId,
      selectedTime: _selectedSlot!.startTime,
      duration: _duration,
      price: price,
      status: BookingStatus.pending,
      createdAt: DateTime.now(),
    );

    try {
      await ref.read(createBookingProvider(booking).future);
      
      // Invalidate related providers
      ref.invalidate(userBookingsProvider(userId));
      ref.invalidate(professionalBookingsProvider(widget.professionalId));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking confirmed!')),
        );
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                ),
          ),
        ],
      ),
    );
  }
}

