import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import '../widgets/metric_card.dart';
import '../widgets/job_card.dart';
import '../widgets/dialogs/add_job_dialog.dart';
import '../theme/app_colors.dart';
import '../providers/job_provider.dart';
import '../models/job.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(jobsProvider);
    final statsAsync = ref.watch(jobStatsProvider);
    final revenueAsync = ref.watch(todayRevenueProvider);
    final pendingAsync = ref.watch(pendingPaymentsProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 32),
              _buildMetricsGrid(context, statsAsync, revenueAsync, pendingAsync),
              const SizedBox(height: 32),
              _buildRecentJobsHeader(context),
              const SizedBox(height: 16),
              _buildRecentJobsList(context, jobsAsync),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const AddJobDialog(),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.primaryForeground,
        shape: const CircleBorder(),
        child: const Icon(LucideIcons.plus),
      ).animate().scale(delay: 500.ms, curve: Curves.bounceOut),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good Morning! 👋';
    } else if (hour < 17) {
      greeting = 'Good Afternoon! 👋';
    } else {
      greeting = 'Good Evening! 👋';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
                  const SizedBox(height: 4),
                  Text(
                    "Here's what's happening at your garage today",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                // TODO: Show notifications
              },
              icon: Stack(
                children: [
                  const Icon(LucideIcons.bell, size: 24),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          decoration: InputDecoration(
            hintText: 'Search jobs, customers...',
            prefixIcon: const Icon(LucideIcons.search, size: 20, color: AppColors.mutedForeground),
            fillColor: AppColors.secondary,
          ),
          onChanged: (value) {
            // TODO: Implement search
          },
        ),
      ],
    );
  }

  Widget _buildMetricsGrid(
    BuildContext context,
    AsyncValue<Map<String, int>> statsAsync,
    AsyncValue<double> revenueAsync,
    AsyncValue<double> pendingAsync,
  ) {
    return statsAsync.when(
      data: (stats) {
        final revenue = revenueAsync.value ?? 0.0;
        final pending = pendingAsync.value ?? 0.0;
        
        return GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.0,
          children: [
            MetricCard(
              title: 'Active Jobs',
              value: '${stats['inProgress'] ?? 0}',
              subtitle: '${stats['booked'] ?? 0} booked',
              icon: const Icon(LucideIcons.wrench),
              variant: MetricVariant.primary,
            ),
            MetricCard(
              title: 'Total Jobs',
              value: '${stats['total'] ?? 0}',
              subtitle: '${stats['completed'] ?? 0} completed',
              icon: const Icon(LucideIcons.car),
              variant: MetricVariant.info,
            ),
            MetricCard(
              title: "Today's Revenue",
              value: '₹${NumberFormat('#,##,###').format(revenue)}',
              subtitle: 'Completed jobs',
              icon: const Icon(LucideIcons.indianRupee),
              variant: MetricVariant.success,
            ),
            MetricCard(
              title: 'Pending Payments',
              value: '₹${NumberFormat('#,##,###').format(pending)}',
              subtitle: '${stats['completed'] ?? 0} invoices',
              icon: const Icon(LucideIcons.clock),
              variant: MetricVariant.warning,
            ),
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Icon(LucideIcons.alertCircle, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                'Error loading metrics',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedForeground,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentJobsHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Jobs',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        TextButton(
          onPressed: () {
            // TODO: Navigate to jobs screen
          },
          child: const Row(
            children: [
              Text('View All', style: TextStyle(color: AppColors.primary)),
              SizedBox(width: 4),
              Icon(LucideIcons.arrowRight, size: 14, color: AppColors.primary),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentJobsList(BuildContext context, AsyncValue<List<Job>> jobsAsync) {
    return jobsAsync.when(
      data: (jobs) {
        if (jobs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  const Icon(
                    LucideIcons.inbox,
                    size: 64,
                    color: AppColors.mutedForeground,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No jobs yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your first job by tapping the + button',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        // Show only the 5 most recent jobs
        final recentJobs = jobs.take(5).toList();

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recentJobs.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final job = recentJobs[index];
            return JobCard(
              id: job.jobCode,
              vehicleNumber: job.vehicleNumber,
              vehicleModel: job.vehicleModel,
              customerName: job.customerName,
              customerPhone: job.customerPhone,
              description: job.description,
              status: job.status,
              createdAt: _getTimeAgo(job.createdAt),
              estimatedAmount: job.estimatedAmount,
              onTap: () {
                // TODO: Navigate to job details
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Job details for ${job.jobCode}')),
                );
              },
            ).animate().fadeIn(delay: (index * 100).ms);
          },
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Icon(LucideIcons.alertCircle, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                'Error loading jobs',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedForeground,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
