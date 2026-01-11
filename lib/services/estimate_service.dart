import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/estimate.dart';

class EstimateService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Estimate>> getEstimates() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('estimates')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List).map((json) => Estimate.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load estimates: $e');
    }
  }

  Future<Estimate> createEstimate({
    required String estimateNumber,
    required String customerName,
    required String customerPhone,
    required String vehicleNumber,
    required String vehicleModel,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    double tax = 0,
    required double total,
    String? notes,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        'user_id': userId,
        'estimate_number': estimateNumber,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'vehicle_number': vehicleNumber,
        'vehicle_model': vehicleModel,
        'items': items,
        'subtotal': subtotal,
        'tax': tax,
        'total': total,
        'notes': notes,
        'status': 'draft',
      };

      final response = await _supabase.from('estimates').insert(data).select().single();
      return Estimate.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create estimate: $e');
    }
  }
}
