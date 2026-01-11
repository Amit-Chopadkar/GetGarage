import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inventory_item.dart';
import '../services/inventory_service.dart';

// Inventory Service Provider
final inventoryServiceProvider = Provider<InventoryService>((ref) {
  return InventoryService();
});

// Inventory Items List Provider
final inventoryItemsProvider = FutureProvider<List<InventoryItem>>((ref) async {
  final inventoryService = ref.watch(inventoryServiceProvider);
  return await inventoryService.getInventoryItems();
});

// Low Stock Items Provider
final lowStockItemsProvider = FutureProvider<List<InventoryItem>>((ref) async {
  final inventoryService = ref.watch(inventoryServiceProvider);
  return await inventoryService.getLowStockItems();
});
