import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/data/database/database_service.dart';
import 'package:trazo/data/repositories/settings_repository.dart';
import 'package:trazo/domain/models/app_settings.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/services/app_lock_provider.dart';
import 'package:trazo/services/auth_providers.dart';
import 'package:trazo/services/auth_service.dart';

/// 14. Settings & Security screen.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _biometricLock = true;
  String _autoLock = 'After 1 min';
  String _currency = 'PKR';
  bool _isSigningOut = false;

  int _autoLockLabelToMinutes(String label) {
    switch (label) {
      case 'Immediately':
        return 0;
      case 'After 5 min':
        return 5;
      case 'After 1 min':
      default:
        return 1;
    }
  }

  String _minutesToAutoLockLabel(int minutes) {
    if (minutes <= 0) return 'Immediately';
    if (minutes >= 5) return 'After 5 min';
    return 'After 1 min';
  }

  @override
  void initState() {
    super.initState();
    final lockState = ref.read(appLockProvider);
    _biometricLock = lockState.biometricEnabled;
    _autoLock = _minutesToAutoLockLabel(lockState.autoLockMinutes);
  }

  Future<void> _persistSettings() async {
    final minutes = _autoLockLabelToMinutes(_autoLock);
    ref.read(appLockProvider.notifier).updatePolicy(
          autoLockMinutes: minutes,
          biometricEnabled: _biometricLock,
        );
    try {
      await SettingsRepository(DatabaseService.instance).save(
        AppSettings(
          autoLockMinutes: minutes,
          currency: _currency,
          biometricEnabled: _biometricLock,
        ),
      );
    } catch (_) {
      // Ignore if DB is not unlocked/available (e.g. widget test).
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Sign out of your Google account? Your encrypted financial data stays safely on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSigningOut = true);
    await ref.read(authServiceProvider).signOut();
    if (!mounted) return;
    setState(() => _isSigningOut = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signed out. Local data remains encrypted.')),
    );
    context.go(AppRoutes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final authAsync = ref.watch(authStateProvider);
    final user = authAsync.valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // ── Account (Identity only) ───────────────────────────────────────
          Text('Account', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          _AccountCard(
            user: user,
            isSigningOut: _isSigningOut,
            onSignOut: _confirmSignOut,
            onSignIn: () => context.push(AppRoutes.signIn),
          ),

          const Divider(height: AppSpacing.xxl),
          Text('Security', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.fingerprint),
            title: const Text('Biometric Lock'),
            value: _biometricLock,
            activeThumbColor: AppColors.primaryGreen,
            onChanged: (v) {
              setState(() => _biometricLock = v);
              _persistSettings();
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.timer_outlined),
            title: const Text('Auto-Lock'),
            trailing: DropdownButton<String>(
              value: _autoLock,
              underline: const SizedBox.shrink(),
              items: const [
                'Immediately',
                'After 1 min',
                'After 5 min',
              ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() => _autoLock = v);
                  _persistSettings();
                }
              },
            ),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.lock_outline),
            title: Text('Database'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Encrypted',
                  style: TextStyle(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.check, color: AppColors.primaryGreen, size: 18),
              ],
            ),
          ),

          const Divider(height: AppSpacing.xxl),
          Text('Data Management', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('Export Encrypted Data'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.restore_outlined),
            title: const Text('Restore from Backup'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          const Divider(height: AppSpacing.xxl),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Currency'),
            trailing: DropdownButton<String>(
              value: _currency,
              underline: const SizedBox.shrink(),
              items: const [
                'PKR',
                'USD',
                'EUR',
              ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _currency = v);
              },
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Reminders'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(AppRoutes.bills),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Lock App Now'),
            trailing: const Icon(Icons.lock_reset),
            onTap: () async {
              await ref.read(appLockProvider.notifier).lock();
              if (!context.mounted) return;
              context.go(AppRoutes.pinLock);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Widget Gallery (Dev)'),
            trailing: const Icon(Icons.widgets_outlined),
            onTap: () => context.push(AppRoutes.gallery),
          ),

          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.accentGreen,
              borderRadius: AppSpacing.radiusMd,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.primaryGreenDark,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Your data is encrypted and stored locally.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primaryGreenDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.user,
    required this.isSigningOut,
    required this.onSignOut,
    required this.onSignIn,
  });

  final AuthUser? user;
  final bool isSigningOut;
  final VoidCallback onSignOut;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: AppSpacing.radiusMd,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.surface,
              child: Icon(Icons.person_outline, color: AppColors.textSecondary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Local Mode', style: AppTextStyles.titleMedium),
                  Text(
                    'Not signed in with Google',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onSignIn,
              child: const Text('Sign In'),
            ),
          ],
        ),
      );
    }

    final initial = (user!.displayName?.isNotEmpty == true
            ? user!.displayName![0]
            : user!.email?.isNotEmpty == true
                ? user!.email![0]
                : 'U')
        .toUpperCase();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: AppSpacing.radiusMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primaryGreen,
                backgroundImage: user!.photoUrl != null
                    ? NetworkImage(user!.photoUrl!)
                    : null,
                child: user!.photoUrl == null
                    ? Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user!.displayName ?? 'Google Account',
                      style: AppTextStyles.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (user!.email != null)
                      Text(
                        user!.email!,
                        style: AppTextStyles.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen,
                  borderRadius: AppSpacing.radiusPill,
                ),
                child: const Text(
                  'Signed in',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreenDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Identity only • Data stays local',
                style: AppTextStyles.bodySmall,
              ),
              TextButton.icon(
                onPressed: isSigningOut ? null : onSignOut,
                icon: isSigningOut
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout, size: 18),
                label: const Text('Sign Out'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
