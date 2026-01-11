import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/estimate.dart';
import '../services/estimate_service.dart';

final estimateServiceProvider = Provider<EstimateService>((ref) => EstimateService());

final estimatesProvider = FutureProvider<List<Estimate>>((ref) async {
  final estimateService = ref.watch(estimateServiceProvider);
  return await estimateService.getEstimates();
});
