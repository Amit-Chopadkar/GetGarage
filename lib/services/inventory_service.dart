import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/inventory_item.dart';

class InventoryService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get all inventory items for the current user
  Future<List<InventoryItem>> getInventoryItems() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('inventory_items')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => InventoryItem.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load inventory items: $e');
    }
  }

  // Create a new inventory item
  Future<InventoryItem> createInventoryItem({
    required String name,
    String? description,
    String? category,
    String? partNumber,
    required int quantity,
    int? minQuantity,
    double? unitPrice,
    String? supplier,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        'user_id': userId,
        'name': name,
        'description': description,
        'category': category,
        'part_number': partNumber,
        'quantity': quantity,
        'min_quantity': minQuantity,
        'unit_price': unitPrice,
        'supplier': supplier,
      };

      final response = await _supabase
          .from('inventory_items')
          .insert(data)
          .select()
          .single();

      return InventoryItem.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create inventory item: $e');
    }
  }

  // Update inventory item
  Future<void> updateInventoryItem(String id, Map<String, dynamic> updates) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('inventory_items')
          .update(updates)
          .eq('id', id)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update inventory item: $e');
    }
  }

  // Delete inventory item
  Future<void> deleteInventoryItem(String id) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('inventory_items')
          .delete()
          .eq('id', id)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to delete inventory item: $e');
    }
  }

  // Get low stock items
  Future<List<InventoryItem>> getLowStockItems() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('inventory_items')
          .select()
          .eq('user_id', userId)
          .filter('quantity', 'lte', 'min_quantity')
          .order('quantity', ascending: true);

      return (response as List)
          .map((json) => InventoryItem.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load low stock items: $e');
    }
  }
}
