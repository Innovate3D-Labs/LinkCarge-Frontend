import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/booking_model.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../shared/widgets/error_widget.dart';
import '../providers/bookings_provider.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    Future.microtask(() {
      ref.read(bookingsProvider.notifier).loadBookings();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingsState = ref.watch(bookingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.teslaRed,
          tabs: const [
            Tab(text: 'As Guest'),
            Tab(text: 'As Host'),
          ],
        ),
      ),
      body: bookingsState.isLoading
          ? const LoadingWidget()
          : bookingsState.error != null
              ? ErrorDisplayWidget(
                  message: bookingsState.error!,
                  onRetry: () {
                    ref.read(bookingsProvider.notifier).loadBookings();
                  },
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBookingsList(bookingsState.guestBookings),
                    _buildBookingsList(bookingsState.hostBookings),
                  ],
                ),
    );
  }

  Widget _buildBookingsList(List<Booking> bookings) {
    if (bookings.isEmpty) {
      return const EmptyStateWidget(
        message: 'No bookings yet',
        icon: Icons.event_busy,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        return _buildBookingCard(bookings[index]);
      },
    );
  }

  Widget _buildBookingCard(Booking booking) {
    final dateFormat = DateFormat('MMM dd, yyyy • HH:mm');
    
    return Card(
      child: InkWell(
        onTap: () {
          _showBookingDetails(booking);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status badge
              Row(
                children: [
                  _buildStatusBadge(booking.status),
                  const Spacer(),
                  Text(
                    '\$${booking.totalAmount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.teslaRed,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Date range
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${dateFormat.format(booking.startDate)} - ${dateFormat.format(booking.endDate)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Energy delivered (if completed)
              if (booking.energyDelivered != null)
                Row(
                  children: [
                    const Icon(Icons.bolt, size: 16, color: AppColors.accentGreen),
                    const SizedBox(width: 8),
                    Text(
                      '${booking.energyDelivered!.toStringAsFixed(2)} kWh delivered',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              
              const SizedBox(height: 12),
              
              // Action buttons
              if (booking.canBeCancelled)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _cancelBooking(booking),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          context.push('/charger/${booking.chargerId}');
                        },
                        child: const Text('View Details'),
                      ),
                    ),
                  ],
                ),
              
              if (booking.status == BookingStatus.confirmed)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _startSession(booking),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Session'),
                  ),
                ),
              
              if (booking.status == BookingStatus.inProgress)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _endSession(booking),
                    icon: const Icon(Icons.stop),
                    label: const Text('End Session'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentGreen,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BookingStatus status) {
    String label;
    Color color;
    IconData icon;

    switch (status) {
      case BookingStatus.pending:
        label = 'Pending';
        color = AppColors.warning;
        icon = Icons.schedule;
        break;
      case BookingStatus.confirmed:
        label = 'Confirmed';
        color = AppColors.info;
        icon = Icons.check_circle;
        break;
      case BookingStatus.inProgress:
        label = 'In Progress';
        color = AppColors.success;
        icon = Icons.bolt;
        break;
      case BookingStatus.completed:
        label = 'Completed';
        color = AppColors.success;
        icon = Icons.done_all;
        break;
      case BookingStatus.cancelled:
        label = 'Cancelled';
        color = AppColors.textSecondary;
        icon = Icons.cancel;
        break;
      case BookingStatus.failed:
        label = 'Failed';
        color = AppColors.error;
        icon = Icons.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showBookingDetails(Booking booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking Details',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 24),
                    _buildDetailRow('Booking ID', booking.id),
                    _buildDetailRow('Price per kWh', '\$${booking.pricePerKwh.toStringAsFixed(2)}'),
                    _buildDetailRow('Total Amount', '\$${booking.totalAmount.toStringAsFixed(2)}'),
                    _buildDetailRow('Platform Fee', '\$${booking.platformFee.toStringAsFixed(2)}'),
                    if (booking.energyDelivered != null)
                      _buildDetailRow('Energy Delivered', '${booking.energyDelivered!.toStringAsFixed(2)} kWh'),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelBooking(Booking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(bookingsProvider.notifier).cancelBooking(booking.id);
    }
  }

  Future<void> _startSession(Booking booking) async {
    await ref.read(bookingsProvider.notifier).startSession(booking.id);
  }

  Future<void> _endSession(Booking booking) async {
    await ref.read(bookingsProvider.notifier).endSession(booking.id);
  }
}

