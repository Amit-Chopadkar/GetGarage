import '../models/job.dart';
import 'supabase_service.dart';
import 'package:uuid/uuid.dart';

class JobService {
  static const String _tableName = 'jobs';
  final _uuid = const Uuid();

  Future<List<Job>> getJobs() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final response = await SupabaseService.client
        .from(_tableName)
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Job.fromJson(json)).toList();
  }

  Future<Job> getJobById(String id) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final response = await SupabaseService.client
        .from(_tableName)
        .select()
        .eq('id', id)
        .eq('user_id', userId)
        .single();

    return Job.fromJson(response);
  }

  Future<List<Job>> getJobsByStatus(JobStatus status) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final response = await SupabaseService.client
        .from(_tableName)
        .select()
        .eq('user_id', userId)
        .eq('status', status.name)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Job.fromJson(json)).toList();
  }

  Future<Job> createJob({
    required String vehicleNumber,
    required String vehicleModel,
    required String customerName,
    required String customerPhone,
    required String description,
    double? estimatedAmount,
  }) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    // Generate job code
    final jobCode = await _generateJobCode();

    final jobData = {
      'id': _uuid.v4(),
      'user_id': userId,
      'job_code': jobCode,
      'vehicle_number': vehicleNumber,
      'vehicle_model': vehicleModel,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'description': description,
      'status': JobStatus.booked.name,
      'estimated_amount': estimatedAmount,
      'created_at': DateTime.now().toIso8601String(),
    };

    final response = await SupabaseService.client
        .from(_tableName)
        .insert(jobData)
        .select()
        .single();

    return Job.fromJson(response);
  }

  Future<Job> updateJob(String id, Map<String, dynamic> updates) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    updates['updated_at'] = DateTime.now().toIso8601String();

    final response = await SupabaseService.client
        .from(_tableName)
        .update(updates)
        .eq('id', id)
        .eq('user_id', userId)
        .select()
        .single();

    return Job.fromJson(response);
  }

  Future<Job> updateJobStatus(String id, JobStatus status) async {
    final updates = {
      'status': status.name,
      if (status == JobStatus.completed) 'completed_at': DateTime.now().toIso8601String(),
    };
    return await updateJob(id, updates);
  }

  Future<void> deleteJob(String id) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    await SupabaseService.client
        .from(_tableName)
        .delete()
        .eq('id', id)
        .eq('user_id', userId);
  }

  Future<Map<String, int>> getJobStats() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final jobs = await getJobs();
    
    return {
      'total': jobs.length,
      'booked': jobs.where((j) => j.status == JobStatus.booked).length,
      'inProgress': jobs.where((j) => j.status == JobStatus.inProgress).length,
      'completed': jobs.where((j) => j.status == JobStatus.completed).length,
      'cancelled': jobs.where((j) => j.status == JobStatus.cancelled).length,
    };
  }

  Future<String> _generateJobCode() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    // Get count of jobs for this user
    final response = await SupabaseService.client
        .from(_tableName)
        .select()
        .eq('user_id', userId);

    final count = (response as List).length + 1;
    return 'JC-${count.toString().padLeft(4, '0')}';
  }

  // Get today's revenue
  Future<double> getTodayRevenue() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);

    final response = await SupabaseService.client
        .from(_tableName)
        .select('final_amount')
        .eq('user_id', userId)
        .eq('status', JobStatus.completed.name)
        .gte('completed_at', startOfDay.toIso8601String());

    double total = 0;
    for (var job in response as List) {
      if (job['final_amount'] != null) {
        total += (job['final_amount'] as num).toDouble();
      }
    }
    return total;
  }

  // Get pending payments
  Future<double> getPendingPayments() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final response = await SupabaseService.client
        .from(_tableName)
        .select('estimated_amount, final_amount')
        .eq('user_id', userId)
        .eq('status', JobStatus.completed.name);

    double total = 0;
    for (var job in response as List) {
      final amount = job['final_amount'] ?? job['estimated_amount'];
      if (amount != null) {
        total += (amount as num).toDouble();
      }
    }
    return total;
  }
}
