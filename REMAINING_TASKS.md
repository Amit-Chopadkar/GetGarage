# 🚀 GetGarage - Complete Implementation Roadmap

## ✅ **FIXED: Supabase Connection Error**

**Issue**: API key was incomplete  
**Solution**: Updated `supabase_config.dart` with the full JWT token

The app should now connect to Supabase successfully! Try signing up again.

---

## 📋 **Remaining Tasks to Complete**

### **Phase 1: Core Functionality** (Priority: HIGH)

#### 1. **Add Job Dialog** ⏰ Est: 2 hours
Create a dialog to add new jobs with all required fields.

**File to create**: `lib/widgets/dialogs/add_job_dialog.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/job_provider.dart';
import '../../theme/app_colors.dart';

class AddJobDialog extends ConsumerStatefulWidget {
  const AddJobDialog({super.key});

  @override
  ConsumerState<AddJobDialog> createState() => _AddJobDialogState();
}

class _AddJobDialogState extends ConsumerState<AddJobDialog> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleNumberController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _estimatedAmountController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _vehicleNumberController.dispose();
    _vehicleModelController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _descriptionController.dispose();
    _estimatedAmountController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final jobService = ref.read(jobServiceProvider);
      await jobService.createJob(
        vehicleNumber: _vehicleNumberController.text.trim(),
        vehicleModel: _vehicleModelController.text.trim(),
        customerName: _customerNameController.text.trim(),
        customerPhone: _customerPhoneController.text.trim(),
        description: _descriptionController.text.trim(),
        estimatedAmount: double.tryParse(_estimatedAmountController.text),
      );

      // Refresh the jobs list
      ref.invalidate(jobsProvider);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Job created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create job: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Add New Job',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                
                // Vehicle Number
                TextFormField(
                  controller: _vehicleNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Vehicle Number',
                    hintText: 'e.g., MH 12 AB 1234',
                  ),
                  textCapitalization: TextCapitalization.characters,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter vehicle number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Vehicle Model
                TextFormField(
                  controller: _vehicleModelController,
                  decoration: const InputDecoration(
                    labelText: 'Vehicle Model',
                    hintText: 'e.g., Honda City 2020',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter vehicle model';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Customer Name
                TextFormField(
                  controller: _customerNameController,
                  decoration: const InputDecoration(
                    labelText: 'Customer Name',
                    hintText: 'Enter customer name',
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter customer name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Customer Phone
                TextFormField(
                  controller: _customerPhoneController,
                  decoration: const InputDecoration(
                    labelText: 'Customer Phone',
                    hintText: '+91 98765 43210',
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter customer phone';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Description
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Describe the work to be done',
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter job description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Estimated Amount
                TextFormField(
                  controller: _estimatedAmountController,
                  decoration: const InputDecoration(
                    labelText: 'Estimated Amount (₹)',
                    hintText: 'Enter estimated amount',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                
                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _isLoading ? null : _handleSubmit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Create Job'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

**Then update dashboard_screen.dart** to show this dialog:

```dart
// In the FloatingActionButton onPressed:
onPressed: () {
  showDialog(
    context: context,
    builder: (context) => const AddJobDialog(),
  );
},
```

---

#### 2. **Logout Functionality** ⏰ Est: 30 mins

**Update**: `lib/screens/main_layout.dart`

Add logout button in the drawer:

```dart
// After the menu items ListView, add:
const Divider(),
ListTile(
  leading: const Icon(LucideIcons.logOut, color: Colors.red),
  title: const Text('Logout', style: TextStyle(color: Colors.red)),
  onTap: () async {
    await SupabaseService.signOut();
    if (context.mounted) {
      context.go('/login');
    }
  },
),
```

---

#### 3. **Customer Service** ⏰ Est: 1 hour

**File to create**: `lib/services/customer_service.dart`

```dart
import '../models/customer.dart';
import 'supabase_service.dart';
import 'package:uuid/uuid.dart';

class CustomerService {
  static const String _tableName = 'customers';
  final _uuid = const Uuid();

  Future<List<Customer>> getCustomers() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final response = await SupabaseService.client
        .from(_tableName)
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Customer.fromJson(json)).toList();
  }

  Future<Customer> createCustomer({
    required String name,
    required String phone,
    String? email,
    String? address,
  }) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    final customerData = {
      'id': _uuid.v4(),
      'user_id': userId,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'created_at': DateTime.now().toIso8601String(),
    };

    final response = await SupabaseService.client
        .from(_tableName)
        .insert(customerData)
        .select()
        .single();

    return Customer.fromJson(response);
  }

  Future<Customer> updateCustomer(String id, Map<String, dynamic> updates) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    updates['updated_at'] = DateTime.now().toIso8601String();

    final response = await SupabaseService.client
        .from(_tableName)
        .update(updates)
        .eq('id', id)
        .eq('user_id', userId)
        .select()
        .single();

    return Customer.fromJson(response);
  }

  Future<void> deleteCustomer(String id) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) throw Exception('User not authenticated');

    await SupabaseService.client
        .from(_tableName)
        .delete()
        .eq('id', id)
        .eq('user_id', userId);
  }
}
```

---

### **Phase 2: Enhanced Features** (Priority: MEDIUM)

#### 4. **Vehicle Service** ⏰ Est: 1 hour
Similar to CustomerService, create CRUD operations for vehicles.

#### 5. **Inventory Service** ⏰ Est: 1 hour
Manage parts and supplies with low stock alerts.

#### 6. **Search Functionality** ⏰ Est: 1 hour
Add search in dashboard and other screens.

---

### **Phase 3: Advanced Features** (Priority: LOW)

#### 7. **Estimates Screen** ⏰ Est: 3 hours
- Create estimates with line items
- Calculate totals with tax
- Generate PDF

#### 8. **Khatabook Screen** ⏰ Est: 2 hours
- Track payments and expenses
- Customer-wise ledger
- Reports

#### 9. **Profile Management** ⏰ Est: 1 hour
- Edit user profile
- Upload avatar
- Update garage details

---

## 🎯 **Quick Wins** (Do These First!)

### 1. **Fix the Current Error** ✅ DONE
- Updated Supabase API key

### 2. **Test Signup/Login** ⏰ 5 mins
1. Refresh the Chrome app (press `r` in terminal)
2. Try signing up again
3. Should work now!

### 3. **Run SQL Schema** ⏰ 2 mins
1. Go to Supabase Dashboard
2. SQL Editor
3. Run `supabase_schema.sql`

### 4. **Add Logout Button** ⏰ 10 mins
Follow instructions in #2 above

### 5. **Add Job Dialog** ⏰ 30 mins
Copy the code from #1 above

---

## 📊 **Progress Tracker**

| Feature | Status | Priority | Est. Time |
|---------|--------|----------|-----------|
| Supabase Connection | ✅ Fixed | HIGH | - |
| Database Schema | ⏳ Pending | HIGH | 2 mins |
| Add Job Dialog | ⏳ Pending | HIGH | 30 mins |
| Logout Button | ⏳ Pending | HIGH | 10 mins |
| Customer Service | ⏳ Pending | MEDIUM | 1 hour |
| Vehicle Service | ⏳ Pending | MEDIUM | 1 hour |
| Inventory Service | ⏳ Pending | MEDIUM | 1 hour |
| Search | ⏳ Pending | MEDIUM | 1 hour |
| Estimates | ⏳ Pending | LOW | 3 hours |
| Khatabook | ⏳ Pending | LOW | 2 hours |
| Profile | ⏳ Pending | LOW | 1 hour |

**Total Estimated Time**: ~12 hours

---

## 🚀 **Next Steps** (In Order)

1. **Refresh the app** in Chrome (press `r` in the flutter terminal)
2. **Test signup** - Should work now with correct API key
3. **Run SQL schema** in Supabase
4. **Test login** and see the dashboard
5. **Add logout button** (10 mins)
6. **Add job dialog** (30 mins)
7. **Test creating a job**
8. **Implement customer service** (1 hour)
9. Continue with other features...

---

## 💡 **Tips for Implementation**

### Code Reusability:
- Copy the pattern from `JobService` for other services
- Use the same provider pattern for all entities
- Reuse dialog components

### Testing:
- Test each feature immediately after implementing
- Use Supabase Table Editor to verify data
- Check RLS policies are working

### Best Practices:
- Always handle loading states
- Show error messages to users
- Validate inputs
- Use transactions for complex operations

---

## 📞 **Need Help?**

If you encounter issues:
1. Check Supabase logs
2. Verify RLS policies
3. Check network tab in browser
4. Look at Flutter console for errors

---

**Status**: ✅ **API KEY FIXED - READY TO TEST!**

**Next Action**: Refresh the app and try signing up again!

---

Created: January 11, 2026  
Last Updated: 12:12 PM IST
