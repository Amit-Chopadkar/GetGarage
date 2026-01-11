import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/customer.dart';

class CustomerService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get all customers for the current user
  Future<List<Customer>> getCustomers() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('customers')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => Customer.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load customers: $e');
    }
  }

  // Create a new customer
  Future<Customer> createCustomer({
    required String name,
    required String phone,
    String? email,
    String? address,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        'user_id': userId,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'total_jobs': 0,
        'total_spent': 0,
      };

      final response = await _supabase
          .from('customers')
          .insert(data)
          .select()
          .single();

      return Customer.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create customer: $e');
    }
  }

  // Update customer
  Future<void> updateCustomer(String id, Map<String, dynamic> updates) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('customers')
          .update(updates)
          .eq('id', id)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update customer: $e');
    }
  }

  // Delete customer
  Future<void> deleteCustomer(String id) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('customers')
          .delete()
          .eq('id', id)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to delete customer: $e');
    }
  }

  // Get customer by ID
  Future<Customer> getCustomerById(String id) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('customers')
          .select()
          .eq('id', id)
          .eq('user_id', userId)
          .single();

      return Customer.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load customer: $e');
    }
  }
}
