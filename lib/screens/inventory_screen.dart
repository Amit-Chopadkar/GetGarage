import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../providers/inventory_provider.dart';
import '../widgets/dialogs/add_inventory_dialog.dart';

class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryAsync = ref.watch(inventoryItemsProvider);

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
                    'Inventory',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                  const SizedBox(height: 4),
                  inventoryAsync.when(
                    data: (items) => Text('${items.length} items in stock', style: const TextStyle(color: AppColors.mutedForeground)),
                    loading: () => const Text('Loading...', style: TextStyle(color: AppColors.mutedForeground)),
                    error: (_, __) => const Text('Error', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: inventoryAsync.when(
                data: (items) {
                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.package, size: 64, color: AppColors.textSecondary.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          Text('No inventory items yet', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          Text('Add parts and supplies to track stock', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary.withOpacity(0.7))),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(inventoryItemsProvider),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final isLowStock = item.isLowStock;
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.card.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isLowStock ? AppColors.destructive.withOpacity(0.5) : AppColors.border.withOpacity(0.5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: (isLowStock ? AppColors.destructive : AppColors.primary).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(LucideIcons.package, color: isLowStock ? AppColors.destructive : AppColors.primary, size: 20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        if (item.category != null) Text(item.category!, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                                      ],
                                    ),
                                  ),
                                  if (isLowStock)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(color: AppColors.destructive.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                                      child: const Text('Low Stock', style: TextStyle(fontSize: 11, color: AppColors.destructive, fontWeight: FontWeight.bold)),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Quantity', style: TextStyle(fontSize: 11, color: AppColors.mutedForeground)),
                                      Text('${item.quantity}', style: TextStyle(fontWeight: FontWeight.bold, color: isLowStock ? AppColors.destructive : null)),
                                    ],
                                  ),
                                  if (item.unitPrice != null)
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        const Text('Unit Price', style: TextStyle(fontSize: 11, color: AppColors.mutedForeground)),
                                        Text('₹${NumberFormat('#,##,###').format(item.unitPrice)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text('Total Value', style: TextStyle(fontSize: 11, color: AppColors.mutedForeground)),
                                      Text('₹${NumberFormat('#,##,###').format(item.totalValue)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                    ],
                                  ),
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
                      Text('Error loading inventory', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => ref.invalidate(inventoryItemsProvider),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const AddInventoryDialog(),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(LucideIcons.plus),
        label: const Text('Add Item'),
      ),
    );
  }
}
