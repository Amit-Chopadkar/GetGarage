import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle.dart';

class VehicleService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get all vehicles for the current user
  Future<List<Vehicle>> getVehicles() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('vehicles')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => Vehicle.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load vehicles: $e');
    }
  }

  // Create a new vehicle
  Future<Vehicle> createVehicle({
    required String customerId,
    required String vehicleNumber,
    required String make,
    required String model,
    int? year,
    String? color,
    String? vinNumber,
    int? mileage,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        'user_id': userId,
        'customer_id': customerId,
        'vehicle_number': vehicleNumber,
        'make': make,
        'model': model,
        'year': year,
        'color': color,
        'vin_number': vinNumber,
        'mileage': mileage,
      };

      final response = await _supabase
          .from('vehicles')
          .insert(data)
          .select()
          .single();

      return Vehicle.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create vehicle: $e');
    }
  }

  // Update vehicle
  Future<void> updateVehicle(String id, Map<String, dynamic> updates) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('vehicles')
          .update(updates)
          .eq('id', id)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update vehicle: $e');
    }
  }

  // Delete vehicle
  Future<void> deleteVehicle(String id) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('vehicles')
          .delete()
          .eq('id', id)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to delete vehicle: $e');
    }
  }

  // Get vehicle by ID
  Future<Vehicle> getVehicleById(String id) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('vehicles')
          .select()
          .eq('id', id)
          .eq('user_id', userId)
          .single();

      return Vehicle.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load vehicle: $e');
    }
  }
}
