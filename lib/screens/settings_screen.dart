import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../services/supabase_service.dart';
import '../providers/user_profile_provider.dart';
import '../services/user_profile_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _garageNameController;
  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  bool _isLoading = false;
  bool _jobUpdates = true;
  bool _lowStockAlerts = true;
  bool _paymentReminders = true;
  bool _whatsappMessages = false;

  @override
  void initState() {
    super.initState();
    _garageNameController = TextEditingController();
    _fullNameController = TextEditingController();
    _phoneController = TextEditingController();
    _addressController = TextEditingController();
  }

  @override
  void dispose() {
    _garageNameController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final userProfileService = ref.read(userProfileServiceProvider);
      
      await userProfileService.updateProfile(
        fullName: _fullNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        garageName: _garageNameController.text.trim(),
        garageAddress: _addressController.text.trim(),
      );

      ref.invalidate(userProfileProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.destructive,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: profileAsync.when(
          data: (profile) {
            // Update controllers when profile loads
            if (profile != null) {
              _garageNameController.text = profile.garageName ?? '';
              _fullNameController.text = profile.fullName ?? '';
              _phoneController.text = profile.phoneNumber ?? '';
              _addressController.text = profile.garageAddress ?? '';
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, profile),
                    const SizedBox(height: 24),
                    _buildGarageProfile(context, profile),
                    const SizedBox(height: 24),
                    _buildNotifications(context),
                    const SizedBox(height: 24),
                    _buildMoreSettingsGrid(context),
                    const SizedBox(height: 32),
                    Center(
                      child: TextButton(
                        onPressed: () async {
                          await SupabaseService.signOut();
                          if (context.mounted) {
                            context.go('/login');
                          }
                        },
                        child: const Text(
                          'Logout',
                          style: TextStyle(
                            color: AppColors.destructive,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'Version 1.0.0',
                        style: TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(LucideIcons.alertCircle, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error loading profile', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red)),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(userProfileProvider),
                  icon: const Icon(LucideIcons.refreshCw),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, dynamic profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Settings',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.1),
        const SizedBox(height: 4),
        Text(
          profile?.email ?? 'Loading...',
          style: const TextStyle(color: AppColors.mutedForeground),
        ),
      ],
    );
  }

  Widget _buildGarageProfile(BuildContext context, dynamic profile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(LucideIcons.building2, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Garage Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('Basic information about your garage', style: TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildTextField('Garage Name', _garageNameController, LucideIcons.building2),
          const SizedBox(height: 16),
          _buildTextField('Your Name', _fullNameController, LucideIcons.user),
          const SizedBox(height: 16),
          _buildTextField('Phone Number', _phoneController, LucideIcons.phone),
          const SizedBox(height: 16),
          _buildTextField('Address', _addressController, LucideIcons.mapPin, maxLines: 2),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _saveProfile,
            icon: _isLoading 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(LucideIcons.save, size: 18),
            label: Text(_isLoading ? 'Saving...' : 'Save Changes'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
      ),
      maxLines: maxLines,
      validator: (value) {
        if (label.contains('*') && (value == null || value.trim().isEmpty)) {
          return 'This field is required';
        }
        return null;
      },
    );
  }

  Widget _buildNotifications(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(LucideIcons.bell, color: AppColors.info, size: 20),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('Configure how you receive alerts', style: TextStyle(fontSize: 12, color: AppColors.mutedForeground)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSwitchTile('Job Updates', 'Get notified when job status changes', _jobUpdates, (v) => setState(() => _jobUpdates = v)),
          const Divider(height: 1, color: AppColors.border),
          _buildSwitchTile('Low Stock Alerts', 'Alert when inventory falls below minimum', _lowStockAlerts, (v) => setState(() => _lowStockAlerts = v)),
          const Divider(height: 1, color: AppColors.border),
          _buildSwitchTile('Payment Reminders', 'Send payment reminders to customers', _paymentReminders, (v) => setState(() => _paymentReminders = v)),
          const Divider(height: 1, color: AppColors.border),
          _buildSwitchTile('WhatsApp Messages', 'Enable WhatsApp notifications', _whatsappMessages, (v) => setState(() => _whatsappMessages = v)),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.mutedForeground)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildMoreSettingsGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _buildSettingCard('Staff Management', 'manage workers', LucideIcons.users, AppColors.success, () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Staff management coming soon!')),
          );
        }),
        _buildSettingCard('Security', 'password & login', LucideIcons.shield, AppColors.warning, () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Security settings coming soon!')),
          );
        }),
        _buildSettingCard('Payment Settings', 'bank & QR info', LucideIcons.creditCard, AppColors.primary, () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Payment settings coming soon!')),
          );
        }),
        _buildSettingCard('Help & Support', 'get assistance', LucideIcons.helpCircle, AppColors.mutedForeground, () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Help & support coming soon!')),
          );
        }),
      ],
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildSettingCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.mutedForeground), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
