import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/availability_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/availability_model.dart';
import '../../models/booking_model.dart';
import '../widgets/navigation_bar.dart';

/// Page for users to book a professional with available time slots
class BookingWithAvailabilityPage extends ConsumerStatefulWidget {
  final String professionalId;
  final String requestId;

  const BookingWithAvailabilityPage({
    super.key,
    required this.professionalId,
    required this.requestId,
  });

  @override
  ConsumerState<BookingWithAvailabilityPage> createState() =>
      _BookingWithAvailabilityPageState();
}

class _BookingWithAvailabilityPageState
    extends ConsumerState<BookingWithAvailabilityPage> {
  DateTime _selectedStartDate = DateTime.now();
  DateTime _selectedEndDate = DateTime.now().add(const Duration(days: 30));
  AvailabilityModel? _selectedSlot;
  final int _defaultDuration = 60; // 1 hour in minutes

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in')),
      );
    }

    final params = AvailableSlotsParams(
      professionalId: widget.professionalId,
      startDate: _selectedStartDate,
      endDate: _selectedEndDate,
    );

    final availableSlotsAsync = ref.watch(availableSlotsProvider(params));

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
                      Text(
                        'Book Appointment',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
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
                                          lastDate: DateTime.now().add(const Duration(days: 365)),
                                        );
                                        if (picked != null) {
                                          setState(() {
                                            _selectedStartDate = picked;
                                          });
                                        }
                                      },
                                      icon: const Icon(Icons.calendar_today),
                                      label: Text(
                                        DateFormat('MMM dd, yyyy').format(_selectedStartDate),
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
                                          lastDate: DateTime.now().add(const Duration(days: 365)),
                                        );
                                        if (picked != null) {
                                          setState(() {
                                            _selectedEndDate = picked;
                                          });
                                        }
                                      },
                                      icon: const Icon(Icons.calendar_today),
                                      label: Text(
                                        DateFormat('MMM dd, yyyy').format(_selectedEndDate),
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
                      // Available slots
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
                                      const Icon(Icons.event_busy, size: 64, color: Colors.grey),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No available slots',
                                        style: Theme.of(context).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'This professional has no available time slots in the selected date range.',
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
                                    DateFormat('EEEE, MMM dd, yyyy').format(entry.key),
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: entry.value.map((slot) {
                                          final isSelected = _selectedSlot?.id == slot.id;
                                          return ChoiceChip(
                                            label: Text(
                                              '${DateFormat('HH:mm').format(slot.startTime)} - ${DateFormat('HH:mm').format(slot.endTime)}',
                                            ),
                                            selected: isSelected,
                                            onSelected: (selected) {
                                              setState(() {
                                                _selectedSlot = selected ? slot : null;
                                              });
                                            },
                                            selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                                            checkmarkColor: Theme.of(context).colorScheme.primary,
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
                        loading: () => const Center(child: CircularProgressIndicator()),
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
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Selected Time Slot',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  DateFormat('EEEE, MMM dd, yyyy').format(_selectedSlot!.startTime),
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '${DateFormat('HH:mm').format(_selectedSlot!.startTime)} - ${DateFormat('HH:mm').format(_selectedSlot!.endTime)}',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () => _confirmBooking(currentUser.id),
                                    child: const Text('Confirm Booking'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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

  Future<void> _confirmBooking(String userId) async {
    if (_selectedSlot == null) return;

    // Get professional hourly rate (you'll need to fetch this)
    // For now, using a placeholder
    const hourlyRate = 50.0;
    final price = (hourlyRate * _defaultDuration / 60);

    final booking = BookingModel(
      id: '', // Will be generated by database
      requestId: widget.requestId,
      professionalId: widget.professionalId,
      userId: userId,
      selectedTime: _selectedSlot!.startTime,
      duration: _defaultDuration,
      price: price,
      status: BookingStatus.pending,
      createdAt: DateTime.now(),
    );

    try {
      await ref.read(createBookingProvider(booking).future);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking confirmed!')),
        );
        Navigator.pop(context);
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


