import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job.dart';
import '../services/job_service.dart';

// Job service provider
final jobServiceProvider = Provider<JobService>((ref) => JobService());

// Jobs list provider
final jobsProvider = FutureProvider<List<Job>>((ref) async {
  final jobService = ref.watch(jobServiceProvider);
  return await jobService.getJobs();
});

// Job stats provider
final jobStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final jobService = ref.watch(jobServiceProvider);
  return await jobService.getJobStats();
});

// Today's revenue provider
final todayRevenueProvider = FutureProvider<double>((ref) async {
  final jobService = ref.watch(jobServiceProvider);
  return await jobService.getTodayRevenue();
});

// Pending payments provider
final pendingPaymentsProvider = FutureProvider<double>((ref) async {
  final jobService = ref.watch(jobServiceProvider);
  return await jobService.getPendingPayments();
});

// Jobs by status provider
final jobsByStatusProvider = FutureProvider.family<List<Job>, JobStatus>((ref, status) async {
  final jobService = ref.watch(jobServiceProvider);
  return await jobService.getJobsByStatus(status);
});

