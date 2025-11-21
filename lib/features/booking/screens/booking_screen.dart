import 'package:flutter/material.dart' hide Card;
import 'package:flutter/material.dart' as material show Card;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../providers/booking_provider.dart';

class BookingScreen extends ConsumerStatefulWidget {
  final String chargerId;

  const BookingScreen({super.key, required this.chargerId});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(bookingProvider.notifier).loadCharger(widget.chargerId);
    });
  }

  Future<void> _selectTime(BuildContext context, bool isStart) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        if (isStart) {
          _startTime = time;
        } else {
          _endTime = time;
        }
      });
    }
  }

  double _calculateTotal() {
    if (_startDate == null || _endDate == null || _startTime == null || _endTime == null) {
      return 0;
    }

    final bookingState = ref.read(bookingProvider);
    if (bookingState.charger == null) return 0;

    final start = DateTime(
      _startDate!.year,
      _startDate!.month,
      _startDate!.day,
      _startTime!.hour,
      _startTime!.minute,
    );

    final end = DateTime(
      _endDate!.year,
      _endDate!.month,
      _endDate!.day,
      _endTime!.hour,
      _endTime!.minute,
    );

    final hours = end.difference(start).inHours;
    // Estimate: 11kW charger * hours * price per kWh
    final estimatedKwh = bookingState.charger!.maxPowerKw * hours;
    return estimatedKwh * bookingState.charger!.pricePerKwh;
  }

  Future<void> _confirmBooking() async {
    if (_startDate == null || _endDate == null || _startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select dates and times')),
      );
      return;
    }

    final start = DateTime(
      _startDate!.year,
      _startDate!.month,
      _startDate!.day,
      _startTime!.hour,
      _startTime!.minute,
    );

    final end = DateTime(
      _endDate!.year,
      _endDate!.month,
      _endDate!.day,
      _endTime!.hour,
      _endTime!.minute,
    );

    final bookingData = {
      'charger_id': widget.chargerId,
      'start_date': start.toIso8601String(),
      'end_date': end.toIso8601String(),
    };

    await ref.read(bookingProvider.notifier).createBooking(bookingData);

    final state = ref.read(bookingProvider);

    if (mounted) {
      if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.error!)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.successBooking)),
        );
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookingProvider);

    if (bookingState.isLoading && bookingState.charger == null) {
      return const Scaffold(body: LoadingWidget());
    }

    final charger = bookingState.charger;
    if (charger == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Charger not found')),
      );
    }

    final total = _calculateTotal();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Charger'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Charger info summary
            material.Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      charger.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            charger.address,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${charger.formattedPrice} • ${charger.maxPowerKw}kW',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.teslaRed,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Date selection
            Text(
              AppStrings.selectDates,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            material.Card(
              child: TableCalendar(
                firstDay: DateTime.now(),
                lastDay: DateTime.now().add(const Duration(days: 90)),
                focusedDay: _startDate ?? DateTime.now(),
                rangeStartDay: _startDate,
                rangeEndDay: _endDate,
                rangeSelectionMode: RangeSelectionMode.enforced,
                onRangeSelected: (start, end, focusedDay) {
                  setState(() {
                    _startDate = start;
                    _endDate = end;
                  });
                },
                calendarStyle: CalendarStyle(
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.teslaRed,
                    shape: BoxShape.circle,
                  ),
                  rangeHighlightColor: AppColors.teslaRed.withOpacity(0.2),
                  rangeStartDecoration: const BoxDecoration(
                    color: AppColors.teslaRed,
                    shape: BoxShape.circle,
                  ),
                  rangeEndDecoration: const BoxDecoration(
                    color: AppColors.teslaRed,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Time selection
            Text(
              'Select Times',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: material.Card(
                    child: InkWell(
                      onTap: () => _selectTime(context, true),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Icon(Icons.access_time),
                            const SizedBox(height: 8),
                            const Text('Start Time'),
                            const SizedBox(height: 4),
                            Text(
                              _startTime?.format(context) ?? '--:--',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: material.Card(
                    child: InkWell(
                      onTap: () => _selectTime(context, false),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Icon(Icons.access_time),
                            const SizedBox(height: 8),
                            const Text('End Time'),
                            const SizedBox(height: 4),
                            Text(
                              _endTime?.format(context) ?? '--:--',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Price breakdown
            material.Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price Breakdown',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    _buildPriceRow('Estimated Total', '\$${total.toStringAsFixed(2)}'),
                    const Divider(height: 24),
                    _buildPriceRow(
                      'Platform Fee (15%)',
                      '\$${(total * 0.15).toStringAsFixed(2)}',
                    ),
                    const Divider(height: 24),
                    _buildPriceRow(
                      'Total Amount',
                      '\$${(total * 1.15).toStringAsFixed(2)}',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Confirm button
            PrimaryButton(
              text: AppStrings.confirmBooking,
              onPressed: _confirmBooking,
              isLoading: bookingState.isLoading,
              icon: Icons.check,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, String amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
              ),
        ),
        Text(
          amount,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: isTotal ? AppColors.teslaRed : null,
              ),
        ),
      ],
    );
  }
}

