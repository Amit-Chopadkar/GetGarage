import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/vehicle.dart';
import '../services/vehicle_service.dart';

// Vehicle Service Provider
final vehicleServiceProvider = Provider<VehicleService>((ref) {
  return VehicleService();
});

// Vehicles List Provider
final vehiclesProvider = FutureProvider<List<Vehicle>>((ref) async {
  final vehicleService = ref.watch(vehicleServiceProvider);
  return await vehicleService.getVehicles();
});

// Vehicle by ID Provider
final vehicleByIdProvider = FutureProvider.family<Vehicle, String>((ref, id) async {
  final vehicleService = ref.watch(vehicleServiceProvider);
  return await vehicleService.getVehicleById(id);
});
