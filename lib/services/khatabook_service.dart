import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/khatabook_entry.dart';

class KhatabookService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<KhatabookEntry>> getEntries() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('khatabook_entries')
          .select()
          .eq('user_id', userId)
          .order('entry_date', ascending: false);

      return (response as List).map((json) => KhatabookEntry.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load entries: $e');
    }
  }

  Future<KhatabookEntry> createEntry({
    String? customerId,
    required String entryType,
    required double amount,
    String? description,
    String? paymentMethod,
    String? referenceNumber,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        'user_id': userId,
        'customer_id': customerId,
        'entry_type': entryType,
        'amount': amount,
        'description': description,
        'payment_method': paymentMethod,
        'reference_number': referenceNumber,
      };

      final response = await _supabase.from('khatabook_entries').insert(data).select().single();
      return KhatabookEntry.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create entry: $e');
    }
  }
}
