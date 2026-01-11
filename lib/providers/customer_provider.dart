import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer.dart';
import '../services/customer_service.dart';

// Customer Service Provider
final customerServiceProvider = Provider<CustomerService>((ref) {
  return CustomerService();
});

// Customers List Provider
final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final customerService = ref.watch(customerServiceProvider);
  return await customerService.getCustomers();
});

// Customer by ID Provider
final customerByIdProvider = FutureProvider.family<Customer, String>((ref, id) async {
  final customerService = ref.watch(customerServiceProvider);
  return await customerService.getCustomerById(id);
});
