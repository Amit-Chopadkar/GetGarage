import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../providers/estimate_provider.dart';
import '../widgets/dialogs/add_estimate_dialog.dart';

class EstimatesScreen extends ConsumerWidget {
  const EstimatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estimatesAsync = ref.watch(estimatesProvider);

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
                  Text('Estimates', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                  const SizedBox(height: 4),
                  estimatesAsync.when(
                    data: (estimates) => Text('${estimates.length} estimates', style: const TextStyle(color: AppColors.mutedForeground)),
                    loading: () => const Text('Loading...', style: TextStyle(color: AppColors.mutedForeground)),
                    error: (_, __) => const Text('Error', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: estimatesAsync.when(
                data: (estimates) {
                  if (estimates.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.fileText, size: 64, color: AppColors.textSecondary.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          Text('No estimates yet', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          Text('Create quotations for customers', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary.withOpacity(0.7))),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(estimatesProvider),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: estimates.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final estimate = estimates[index];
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
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(estimate.estimateNumber, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: AppColors.secondary, borderRadius: BorderRadius.circular(6)),
                                    child: Text(estimate.status.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(estimate.customerName, style: const TextStyle(color: AppColors.mutedForeground)),
                              Text(estimate.vehicleNumber, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Total', style: TextStyle(fontSize: 11, color: AppColors.mutedForeground)),
                                  Text('₹${NumberFormat('#,##,###').format(estimate.total)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
                                ],
                              ),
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
                      Text('Error loading estimates', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(onPressed: () => ref.invalidate(estimatesProvider), icon: const Icon(LucideIcons.refreshCw), label: const Text('Retry')),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const AddEstimateDialog(),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(LucideIcons.plus),
        label: const Text('New Estimate'),
      ),
    );
  }
}
