import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/loading_widget.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.isLoading) {
      return const Scaffold(
        body: LoadingWidget(),
      );
    }

    final user = authState.user;
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profile),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              _showSettingsBottomSheet(context, ref);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),
            
            // Profile header
            _buildProfileHeader(context, user),
            
            const SizedBox(height: 32),
            
            // Stats
            _buildStats(context, user),
            
            const SizedBox(height: 24),
            
            // Verification status
            _buildVerificationCard(context, user),
            
            const SizedBox(height: 16),
            
            // Vehicle info
            if (user.vehicle != null)
              _buildVehicleCard(context, user),
            
            const SizedBox(height: 16),
            
            // Host mode toggle
            _buildHostModeCard(context, ref, user),
            
            const SizedBox(height: 24),
            
            // Action buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  PrimaryButton(
                    text: 'Edit Profile',
                    onPressed: () {
                      // TODO: Navigate to edit profile
                    },
                    icon: Icons.edit,
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    text: AppStrings.logout,
                    onPressed: () async {
                      await ref.read(authProvider.notifier).logout();
                    },
                    icon: Icons.logout,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, user) {
    return Column(
      children: [
        // Avatar
        Stack(
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: AppColors.teslaGray,
              backgroundImage: user.avatar != null
                  ? CachedNetworkImageProvider(user.avatar!)
                  : null,
              child: user.avatar == null
                  ? Text(
                      user.initials,
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: AppColors.teslaWhite,
                          ),
                    )
                  : null,
            ),
            if (user.isVerified)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.accentBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified,
                    color: AppColors.teslaWhite,
                    size: 20,
                  ),
                ),
              ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Name
        Text(
          user.fullName,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        
        const SizedBox(height: 4),
        
        // Email
        Text(
          user.email,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildStats(BuildContext context, user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              context,
              'Bookings',
              user.stats.totalBookings.toString(),
              Icons.event_note,
            ),
          ),
          Expanded(
            child: _buildStatItem(
              context,
              'Hostings',
              user.stats.totalHostings.toString(),
              Icons.home,
            ),
          ),
          Expanded(
            child: _buildStatItem(
              context,
              'kWh Shared',
              user.stats.totalEnergyShared.toStringAsFixed(0),
              Icons.bolt,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: AppColors.teslaRed, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationCard(BuildContext context, user) {
    final verification = user.verification;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.shield, color: AppColors.accentBlue),
                const SizedBox(width: 8),
                Text(
                  AppStrings.verification,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildVerificationItem(
              context,
              'Email',
              verification?.emailVerified ?? false,
            ),
            _buildVerificationItem(
              context,
              'Phone',
              verification?.phoneVerified ?? false,
            ),
            _buildVerificationItem(
              context,
              'ID Document',
              verification?.idVerified ?? false,
            ),
            _buildVerificationItem(
              context,
              'Tesla Vehicle',
              verification?.vehicleVerified ?? false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationItem(
    BuildContext context,
    String label,
    bool isVerified,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            isVerified ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isVerified ? AppColors.success : AppColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(BuildContext context, user) {
    final vehicle = user.vehicle!;
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.directions_car, color: AppColors.teslaRed),
                const SizedBox(width: 8),
                Text(
                  AppStrings.myVehicle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              vehicle.displayName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${vehicle.model} • VIN: ${vehicle.vin.substring(vehicle.vin.length - 6)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (vehicle.batteryLevel != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.battery_charging_full,
                    color: AppColors.success,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${vehicle.batteryLevel}% • ${vehicle.range} km range',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHostModeCard(BuildContext context, WidgetRef ref, user) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              user.isHost ? Icons.home : Icons.person,
              color: AppColors.teslaRed,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.isHost ? AppStrings.hostMode : AppStrings.guestMode,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.isHost
                        ? 'Share your charger with others'
                        : 'Find and book chargers',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Switch(
              value: user.isHost,
              onChanged: (value) {
                ref.read(authProvider.notifier).updateUser({
                  'is_host': value,
                });
              },
              activeColor: AppColors.teslaRed,
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.dark_mode),
                title: const Text('Dark Mode'),
                trailing: Switch(
                  value: Theme.of(context).brightness == Brightness.dark,
                  onChanged: (value) {
                    ref.read(themeModeProvider.notifier).toggleTheme();
                  },
                ),
              ),
              ListTile(
                leading: const Icon(Icons.notifications),
                title: const Text('Notifications'),
                onTap: () {
                  // TODO: Open notification settings
                },
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip),
                title: const Text('Privacy'),
                onTap: () {
                  // TODO: Open privacy settings
                },
              ),
              ListTile(
                leading: const Icon(Icons.help),
                title: const Text('Help & Support'),
                onTap: () {
                  // TODO: Open help
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

