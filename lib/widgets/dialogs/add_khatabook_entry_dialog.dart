import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../theme/app_colors.dart';
import '../../services/khatabook_service.dart';
import '../../providers/khatabook_provider.dart';
import '../../providers/customer_provider.dart';

class AddKhatabookEntryDialog extends ConsumerStatefulWidget {
  const AddKhatabookEntryDialog({super.key});

  @override
  ConsumerState<AddKhatabookEntryDialog> createState() => _AddKhatabookEntryDialogState();
}

class _AddKhatabookEntryDialogState extends ConsumerState<AddKhatabookEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _referenceController = TextEditingController();
  
  String _entryType = 'payment_received';
  String? _selectedCustomerId;
  String _paymentMethod = 'cash';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _entryTypes = [
    {'value': 'payment_received', 'label': 'Payment Received', 'icon': LucideIcons.arrowDownLeft, 'color': AppColors.success},
    {'value': 'payment_made', 'label': 'Payment Made', 'icon': LucideIcons.arrowUpRight, 'color': AppColors.destructive},
    {'value': 'credit', 'label': 'Credit Given', 'icon': LucideIcons.handCoins, 'color': AppColors.warning},
    {'value': 'debit', 'label': 'Debit Taken', 'icon': LucideIcons.wallet, 'color': AppColors.info},
  ];

  final List<Map<String, String>> _paymentMethods = [
    {'value': 'cash', 'label': 'Cash', 'icon': 'banknote'},
    {'value': 'upi', 'label': 'UPI', 'icon': 'smartphone'},
    {'value': 'card', 'label': 'Card', 'icon': 'creditCard'},
    {'value': 'bank_transfer', 'label': 'Bank Transfer', 'icon': 'building'},
    {'value': 'cheque', 'label': 'Cheque', 'icon': 'fileText'},
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final khatabookService = ref.read(khatabookServiceProvider);
      
      await khatabookService.createEntry(
        customerId: _selectedCustomerId,
        entryType: _entryType,
        amount: double.parse(_amountController.text.trim()),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        paymentMethod: _paymentMethod,
        referenceNumber: _referenceController.text.trim().isEmpty ? null : _referenceController.text.trim(),
      );

      ref.invalidate(khatabookEntriesProvider);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entry added successfully!'), backgroundColor: AppColors.success),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.destructive),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customersProvider);

    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(LucideIcons.bookOpen, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(child: Text('Add Khatabook Entry', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(LucideIcons.x)),
                ],
              ),
              const SizedBox(height: 24),
              
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Entry Type Selection
                      const Text('Entry Type *', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _entryTypes.map((type) {
                          final isSelected = _entryType == type['value'];
                          return InkWell(
                            onTap: () => setState(() => _entryType = type['value'] as String),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? (type['color'] as Color).withOpacity(0.1) : AppColors.secondary,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? (type['color'] as Color) : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(type['icon'] as IconData, size: 18, color: isSelected ? (type['color'] as Color) : AppColors.mutedForeground),
                                  const SizedBox(width: 8),
                                  Text(
                                    type['label'] as String,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      color: isSelected ? (type['color'] as Color) : AppColors.mutedForeground,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // Amount
                      TextFormField(
                        controller: _amountController,
                        decoration: const InputDecoration(
                          labelText: 'Amount *',
                          hintText: 'Enter amount',
                          prefixIcon: Icon(LucideIcons.indianRupee, size: 20),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Required';
                          if (double.tryParse(v) == null) return 'Invalid amount';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Customer (Optional)
                      customersAsync.when(
                        data: (customers) {
                          if (customers.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DropdownButtonFormField<String>(
                                value: _selectedCustomerId,
                                decoration: const InputDecoration(
                                  labelText: 'Customer (Optional)',
                                  prefixIcon: Icon(LucideIcons.user, size: 20),
                                ),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('No customer')),
                                  ...customers.map((customer) => DropdownMenuItem(
                                    value: customer.id,
                                    child: Text(customer.name),
                                  )),
                                ],
                                onChanged: (value) => setState(() => _selectedCustomerId = value),
                              ),
                              const SizedBox(height: 16),
                            ],
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),

                      // Payment Method
                      const Text('Payment Method', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _paymentMethods.map((method) {
                          final isSelected = _paymentMethod == method['value'];
                          return InkWell(
                            onTap: () => setState(() => _paymentMethod = method['value']!),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.secondary,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? AppColors.primary : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                method['label']!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? AppColors.primary : AppColors.mutedForeground,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Reference Number
                      TextFormField(
                        controller: _referenceController,
                        decoration: const InputDecoration(
                          labelText: 'Reference Number (Optional)',
                          hintText: 'Transaction ID, Cheque No, etc.',
                          prefixIcon: Icon(LucideIcons.hash, size: 20),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description (Optional)',
                          hintText: 'Add notes about this transaction',
                          prefixIcon: Icon(LucideIcons.fileText, size: 20),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _submitForm,
                    icon: _isLoading
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(LucideIcons.check, size: 18),
                    label: Text(_isLoading ? 'Adding...' : 'Add Entry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
