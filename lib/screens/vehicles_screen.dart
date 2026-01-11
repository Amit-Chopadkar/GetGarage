import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../providers/vehicle_provider.dart';

class VehiclesScreen extends ConsumerWidget {
  const VehiclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehiclesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vehicles',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                  const SizedBox(height: 4),
                  vehiclesAsync.when(
                    data: (vehicles) => Text(
                      '${vehicles.length} vehicles',
                      style: const TextStyle(color: AppColors.mutedForeground),
                    ),
                    loading: () => const Text('Loading...', style: TextStyle(color: AppColors.mutedForeground)),
                    error: (_, __) => const Text('Error', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: vehiclesAsync.when(
                data: (vehicles) {
                  if (vehicles.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.car, size: 64, color: AppColors.textSecondary.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          Text('No vehicles yet', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          Text('Vehicles will appear here when you create jobs', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary.withOpacity(0.7))),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(vehiclesProvider),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: vehicles.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final vehicle = vehicles[index];
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.card.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border.withOpacity(0.5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(LucideIcons.car, color: AppColors.primary, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(vehicle.vehicleNumber, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        Text(vehicle.displayName, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (vehicle.color != null || vehicle.mileage != null) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    if (vehicle.color != null) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(6)),
                                        child: Text(vehicle.color!, style: const TextStyle(fontSize: 11)),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    if (vehicle.mileage != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(6)),
                                        child: Text('${vehicle.mileage} km', style: const TextStyle(fontSize: 11)),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ).animate().fadeIn(delay: (index * 50).ms);
                      },
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(LucideIcons.alertCircle, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error loading vehicles', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => ref.invalidate(vehiclesProvider),
                        icon: const Icon(LucideIcons.refreshCw),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
