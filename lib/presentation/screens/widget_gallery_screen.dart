import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/bill_card.dart';
import 'package:trazo/presentation/widgets/confidence_banner.dart';
import 'package:trazo/presentation/widgets/pin_pad.dart';
import 'package:trazo/presentation/widgets/section_header.dart';
import 'package:trazo/presentation/widgets/stat_card.dart';
import 'package:trazo/presentation/widgets/transaction_list_tile.dart';
import 'package:trazo/presentation/widgets/trazo_button.dart';
import 'package:trazo/presentation/widgets/trazo_chip.dart';
import 'package:trazo/presentation/widgets/trazo_input_field.dart';
import 'package:trazo/presentation/widgets/trazo_search_bar.dart';

/// Temporary screen showcasing every reusable Trazo widget for visual QA
/// against the design mockups.
class WidgetGalleryScreen extends StatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  String _selectedChip = 'All';
  String _enteredPin = '';

  static const _categories = ['All', 'Food', 'Transport', 'Utilities'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trazo Widget Gallery'),
        actions: [
          TextButton(
            onPressed: () => context.go(AppRoutes.dashboard),
            child: const Text('Dashboard'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Buttons'),
            TrazoButton(
              label: 'Get Started',
              onPressed: () {},
              variant: TrazoButtonVariant.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            TrazoButton(
              label: 'Cancel',
              onPressed: () {},
              variant: TrazoButtonVariant.secondary,
            ),
            const SizedBox(height: AppSpacing.md),
            TrazoButton(
              label: 'Delete',
              onPressed: () {},
              variant: TrazoButtonVariant.danger,
            ),
            const SizedBox(height: AppSpacing.md),
            TrazoButton(
              label: 'Saving...',
              onPressed: () {},
              variant: TrazoButtonVariant.primary,
              isLoading: true,
            ),
            const SizedBox(height: AppSpacing.md),
            TrazoButton(
              label: 'Pick from Gallery',
              onPressed: () {},
              variant: TrazoButtonVariant.primary,
              icon: Icons.photo_library_outlined,
            ),
            const Divider(height: AppSpacing.xxxl),

            _buildSectionTitle('Input Fields'),
            const TrazoInputField(
              label: 'Merchant',
              hint: 'e.g. K-Electric',
            ),
            const SizedBox(height: AppSpacing.md),
            const TrazoInputField(
              label: 'Amount',
              hint: '0',
              prefixText: 'Rs. ',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.md),
            const TrazoInputField(
              label: 'Backup Password',
              hint: 'Enter password',
              obscureText: true,
            ),
            const SizedBox(height: AppSpacing.md),
            const TrazoSearchBar(hint: 'Search transactions...'),
            const Divider(height: AppSpacing.xxxl),

            _buildSectionTitle('Chips'),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _categories
                  .map(
                    (cat) => TrazoChip(
                      label: cat,
                      isSelected: _selectedChip == cat,
                      onTap: () => setState(() => _selectedChip = cat),
                    ),
                  )
                  .toList(),
            ),
            const Divider(height: AppSpacing.xxxl),

            _buildSectionTitle('Transaction Tiles'),
            TrazoTransactionTile(
              title: 'Pizza Hut',
              subtitle: 'Food',
              amount: 'Rs. 1,250',
              date: '24 Nov',
              categoryIcon: Icons.restaurant,
              onTap: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            TrazoTransactionTile(
              title: 'Careem',
              subtitle: 'Transport',
              amount: 'Rs. 650',
              date: '23 Nov',
              categoryIcon: Icons.directions_car,
              onTap: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            TrazoTransactionTile(
              title: 'K-Electric',
              subtitle: 'Utilities',
              amount: 'Rs. 4,250',
              date: '22 Nov',
              categoryIcon: Icons.bolt,
              onTap: () {},
            ),
            const Divider(height: AppSpacing.xxxl),

            _buildSectionTitle('Bill Cards'),
            TrazoBillCard(
              title: 'Internet',
              payee: 'PTCL',
              amount: 'Rs. 5,000',
              dueDate: 'Due: 25 Nov',
              iconData: Icons.wifi,
              isUpcoming: true,
              onTap: () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            TrazoBillCard(
              title: 'Rent',
              payee: 'Landlord',
              amount: 'Rs. 15,000',
              dueDate: 'Due: 01 Dec',
              iconData: Icons.home_outlined,
              isUpcoming: true,
              onTap: () {},
            ),
            const Divider(height: AppSpacing.xxxl),

            _buildSectionTitle('Stat Cards'),
            const Row(
              children: [
                Expanded(
                  child: TrazoStatCard(
                    label: 'Monthly Spending',
                    value: 'Rs. 48,250',
                    trend: '+12%',
                    trendPositive: false,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TrazoStatCard(
                    label: 'Income',
                    value: 'Rs. 75,000',
                    trend: '+5%',
                    trendPositive: true,
                  ),
                ),
              ],
            ),
            const Divider(height: AppSpacing.xxxl),

            _buildSectionTitle('Section Headers'),
            TrazoSectionHeader(
              title: 'Upcoming Bills',
              actionLabel: 'View All',
              onAction: () => context.go(AppRoutes.bills),
            ),
            const Divider(height: AppSpacing.xxxl),

            _buildSectionTitle('PIN Pad'),
            Center(
              child: Column(
                children: [
                  TrazoPinPad(
                    onPinEntered: (pin) => setState(() => _enteredPin = pin),
                  ),
                  if (_enteredPin.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Last entered PIN: $_enteredPin',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const Divider(height: AppSpacing.xxxl),

            _buildSectionTitle('Confidence Banners'),
            const TrazoConfidenceBanner(
              message: 'Low confidence. Please confirm.',
              level: ConfidenceLevel.low,
            ),
            const SizedBox(height: AppSpacing.md),
            const TrazoConfidenceBanner(
              message: 'All fields detected with high confidence.',
              level: ConfidenceLevel.high,
            ),
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(
        title,
        style: AppTextStyles.headingMedium.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
