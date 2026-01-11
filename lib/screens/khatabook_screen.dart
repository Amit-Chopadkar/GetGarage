import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../providers/khatabook_provider.dart';
import '../widgets/dialogs/add_khatabook_dialog.dart';

class KhatabookScreen extends ConsumerWidget {
  const KhatabookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(khatabookEntriesProvider);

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
                  Text('Khatabook', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                  const SizedBox(height: 4),
                  entriesAsync.when(
                    data: (entries) => Text('${entries.length} transactions', style: const TextStyle(color: AppColors.mutedForeground)),
                    loading: () => const Text('Loading...', style: TextStyle(color: AppColors.mutedForeground)),
                    error: (_, __) => const Text('Error', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: entriesAsync.when(
                data: (entries) {
                  if (entries.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.bookOpen, size: 64, color: AppColors.textSecondary.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          Text('No transactions yet', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          Text('Track payments and financial records', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary.withOpacity(0.7))),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(khatabookEntriesProvider),
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final isCredit = entry.entryType == 'credit' || entry.entryType == 'payment_received';
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.card.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border.withOpacity(0.5)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: (isCredit ? AppColors.success : AppColors.destructive).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(isCredit ? LucideIcons.arrowDownLeft : LucideIcons.arrowUpRight, color: isCredit ? AppColors.success : AppColors.destructive, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(entry.entryType.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                    if (entry.description != null) Text(entry.description!, style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                                    Text(DateFormat('dd MMM yyyy').format(entry.entryDate), style: const TextStyle(fontSize: 11, color: AppColors.mutedForeground)),
                                  ],
                                ),
                              ),
                              Text('${isCredit ? '+' : '-'}₹${NumberFormat('#,##,###').format(entry.amount)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isCredit ? AppColors.success : AppColors.destructive)),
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
                      Text('Error loading entries', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(onPressed: () => ref.invalidate(khatabookEntriesProvider), icon: const Icon(LucideIcons.refreshCw), label: const Text('Retry')),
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
            builder: (context) => const AddKhatabookDialog(),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(LucideIcons.plus),
        label: const Text('Add Entry'),
      ),
    );
  }
}
