import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/request_provider.dart';
import '../../providers/professional_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/chat_provider.dart';
import '../../models/booking_model.dart';
import '../widgets/navigation_bar.dart';

/// Booking flow page
class BookingFlowPage extends ConsumerStatefulWidget {
  final String requestId;
  final String professionalId;

  const BookingFlowPage({
    super.key,
    required this.requestId,
    required this.professionalId,
  });

  @override
  ConsumerState<BookingFlowPage> createState() => _BookingFlowPageState();
}

class _BookingFlowPageState extends ConsumerState<BookingFlowPage> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _duration = 60; // minutes
  bool _isLoading = false;

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _confirmBooking() async {
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date and time')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final currentUser = ref.read(currentUserProvider).valueOrNull;
      if (currentUser == null) {
        if (mounted) {
          context.go('/login');
        }
        return;
      }

      final request = await ref.read(requestProvider(widget.requestId).future);
      final professional = await ref.read(professionalByIdProvider(widget.professionalId).future);

      if (request == null || professional == null) {
        throw Exception('Request or professional not found');
      }

      final selectedDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      final price = (professional.hourlyRate * _duration / 60);

      final booking = BookingModel(
        id: '',
        requestId: widget.requestId,
        professionalId: widget.professionalId,
        userId: currentUser.id,
        selectedTime: selectedDateTime,
        duration: _duration,
        price: price,
        status: BookingStatus.pending,
        createdAt: DateTime.now(),
      );

      final bookingService = ref.read(bookingServiceProvider);
      await bookingService.createBooking(booking);

      // Get or create chat
      final chatService = ref.read(chatServiceProvider);
      final chat = await chatService.getOrCreateChat(
        user1Id: currentUser.id,
        user2Id: professional.userId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking created successfully')),
        );
        context.go('/chat/${chat.id}');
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
    final requestAsync = ref.watch(requestProvider(widget.requestId));
    final professionalAsync = ref.watch(professionalByIdProvider(widget.professionalId));

    return Scaffold(
      body: Column(
        children: [
          const AppNavigationBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Book Consultation',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 32),
                    requestAsync.when(
                      data: (request) {
                        if (request == null) {
                          return const Text('Request not found');
                        }
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  request.title,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(request.description),
                              ],
                            ),
                          ),
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (e, s) => Text('Error: $e'),
                    ),
                    const SizedBox(height: 24),
                    professionalAsync.when(
                      data: (professional) {
                        if (professional == null) {
                          return const Text('Professional not found');
                        }
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Rate: \$${professional.hourlyRate.toStringAsFixed(0)}/hour',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (e, s) => Text('Error: $e'),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Select Date',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _selectDate,
                      child: Text(
                        _selectedDate == null
                            ? 'Choose Date'
                            : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Select Time',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _selectTime,
                      child: Text(
                        _selectedTime == null
                            ? 'Choose Time'
                            : _selectedTime!.format(context),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Duration (minutes)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _duration,
                      items: [30, 60, 90, 120].map((dur) {
                        return DropdownMenuItem(
                          value: dur,
                          child: Text('$dur minutes'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _duration = value);
                        }
                      },
                    ),
                    const SizedBox(height: 32),
                    Builder(
                      builder: (context) {
                        final professional = professionalAsync.valueOrNull;
                        if (professional == null) {
                          return const SizedBox();
                        }
                        final totalPrice = (professional.hourlyRate * _duration / 60);
                        return Card(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total Price',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  '\$${totalPrice.toStringAsFixed(2)}',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _confirmBooking,
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Confirm Booking'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

