import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/khatabook_entry.dart';
import '../services/khatabook_service.dart';

final khatabookServiceProvider = Provider<KhatabookService>((ref) => KhatabookService());

final khatabookEntriesProvider = FutureProvider<List<KhatabookEntry>>((ref) async {
  final khatabookService = ref.watch(khatabookServiceProvider);
  return await khatabookService.getEntries();
});
