import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// 14. Settings & Security screen.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _biometricLock = true;
  String _autoLock = 'After 1 min';
  String _currency = 'PKR';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Security', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.fingerprint),
            title: const Text('Biometric Lock'),
            value: _biometricLock,
            activeThumbColor: AppColors.primaryGreen,
            onChanged: (v) => setState(() => _biometricLock = v),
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
                if (v != null) setState(() => _autoLock = v);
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
            onTap: () => context.go(AppRoutes.pinLock),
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
