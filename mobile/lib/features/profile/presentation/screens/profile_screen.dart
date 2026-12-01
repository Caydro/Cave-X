import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:cave_x/core/errors/exceptions.dart';
import 'package:cave_x/core/network/api_client.dart';
import 'package:cave_x/core/theme/app_colors.dart';
import 'package:cave_x/core/widgets/cyber_snackbar.dart';
import 'package:cave_x/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:cave_x/features/auth/presentation/cubit/auth_state.dart';
import '../widgets/edit_profile_dialog.dart';
import '../widgets/security_password_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isResettingDatabase = false;

  Future<void> _resetDatabase() async {
    if (_isResettingDatabase) return;
    setState(() => _isResettingDatabase = true);

    try {
      final response = await sl<ApiClient>().post('admin/database/reset');
      if (!mounted) return;
      final data = response.data;
      final subtitle = data is Map<String, dynamic>
          ? data['message'] as String?
          : null;
      CyberSnackBar.showSuccess(
        context: context,
        title: 'Database Reset Complete',
        subtitle: subtitle ??
            'All dummy data wiped. Admin account & roles preserved.',
        actionLabel: 'OK',
        onAction: () {},
      );
    } on ServerException catch (e) {
      if (!mounted) return;
      CyberSnackBar.showError(context: context, message: e.message);
    } on NetworkException catch (e) {
      if (!mounted) return;
      CyberSnackBar.showError(context: context, message: e.message);
    } catch (e) {
      if (!mounted) return;
      CyberSnackBar.showError(
        context: context,
        message: 'Failed to reset database: $e',
      );
    } finally {
      if (mounted) {
        setState(() => _isResettingDatabase = false);
      }
    }
  }

  void _showResetDatabaseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.stateError, width: 1),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.stateError),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Reset Database for Production?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'This will permanently wipe all dummy products, listings, chats, orders, and carts while keeping the admin account & roles. This action cannot be undone.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _resetDatabase();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.stateError,
                foregroundColor: Colors.white,
                minimumSize: const Size(80, 36),
              ),
              child: const Text('Reset Database'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.stateError, width: 1),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.stateError),
              SizedBox(width: 8),
              Text(
                'Delete Account',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to delete your Cave X account? All personal data, order histories, and saved builds will be permanently wiped and cannot be recovered.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<AuthCubit>().deleteAccount();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.stateError,
                foregroundColor: Colors.white,
                minimumSize: const Size(80, 36),
              ),
              child: const Text('Delete Permanently'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Hub'),
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppColors.stateError),
            );
          }
        },
        builder: (context, state) {
          if (state is Authenticated) {
            final user = state.user;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Profile Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: AppColors.primaryCyan.withAlpha(40),
                              child: Text(
                                user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                                style: const TextStyle(
                                  color: AppColors.primaryCyan,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  if (user.phone != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      user.phone!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.primaryCyan,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppColors.primaryCyan, size: 20),
                              tooltip: 'Edit Profile',
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => EditProfileDialog(user: user),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(color: AppColors.borderSubtle),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.stateSuccess.withAlpha(30),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.stateSuccess),
                              ),
                              child: const Text(
                                'ACTIVE',
                                style: TextStyle(
                                  color: AppColors.stateSuccess,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (user.isPhoneVerified)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryCyan.withAlpha(30),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppColors.primaryCyan),
                                ),
                                child: const Text(
                                  'VERIFIED PHONE',
                                  style: TextStyle(
                                    color: AppColors.primaryCyan,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            for (final role in user.roles)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceElevated,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppColors.borderSubtle),
                                ),
                                child: Text(
                                  role.toUpperCase(),
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Hub Menu Items
                  _buildMenuItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'Order History',
                    subtitle: 'Track live shipments, invoices and deliveries',
                    onTap: () => context.push('/orders'),
                  ),
                  _buildMenuItem(
                    icon: Icons.notifications_none_outlined,
                    title: 'Notifications & Alerts',
                    subtitle: 'Order tracking updates, price drops and announcements',
                    onTap: () => context.push('/notifications'),
                  ),
                  _buildMenuItem(
                    icon: Icons.location_on_outlined,
                    title: 'Shipping Addresses',
                    subtitle: 'Saved delivery locations across Egypt & GPS pinpointing',
                    onTap: () => context.push('/addresses'),
                  ),
                  _buildMenuItem(
                    icon: Icons.memory_outlined,
                    title: 'Saved Rig Builds',
                    subtitle: 'Custom PC builder configurations and bookmarks',
                    onTap: () => context.push('/saved-builds'),
                  ),
                  _buildMenuItem(
                    icon: Icons.security_outlined,
                    title: 'Security & Password',
                    subtitle: 'Change password and manage 2FA security',
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => SecurityPasswordDialog(user: user),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  if (user.isAdmin) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.stateError.withAlpha(100),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.admin_panel_settings_outlined,
                                color: AppColors.stateError,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Database & Production Tools',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Prepare the backend for production by clearing seeded and test data.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isResettingDatabase
                                  ? null
                                  : () => _showResetDatabaseDialog(context),
                              icon: _isResettingDatabase
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.restore_from_trash_outlined,
                                      size: 18,
                                    ),
                              label: Text(
                                _isResettingDatabase
                                    ? 'Resetting Database...'
                                    : 'Restore Empty Database (Production Reset)',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.stateError,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Logout Button
                  OutlinedButton.icon(
                    onPressed: () => context.read<AuthCubit>().logout(),
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text('Log Out'),
                  ),

                  const SizedBox(height: 16),

                  // Account Deletion Button (Store Release Requirement)
                  Center(
                    child: TextButton.icon(
                      onPressed: () => _showDeleteAccountDialog(context),
                      icon: const Icon(Icons.delete_forever, color: AppColors.stateError, size: 18),
                      label: const Text(
                        'Delete Account & Personal Data',
                        style: TextStyle(
                          color: AppColors.stateError,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          // Guest / Unauthenticated State
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.account_circle_outlined, size: 72, color: AppColors.primaryCyan),
                const SizedBox(height: 16),
                const Text(
                  'Sign In to Your Account',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Access your saved PC builds, track recent orders, and get exclusive maker discounts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: () => context.push('/login'),
                  child: const Text('Sign In'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.push('/register'),
                  child: const Text('Create Account'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primaryCyan),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
        onTap: onTap,
      ),
    );
  }
}
