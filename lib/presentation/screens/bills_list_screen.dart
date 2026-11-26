import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/bill_card.dart';

/// 12. Bills List screen with "+ Add Bill" action and upcoming bill cards.
class BillsListScreen extends StatelessWidget {
  const BillsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: 'Settings',
          onPressed: () => context.push(AppRoutes.settings),
        ),
        title: Text('Bills', style: AppTextStyles.headingMedium),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: FilledButton.icon(
              onPressed: () => context.push(AppRoutes.addBill),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryGreenDark,
                foregroundColor: AppColors.textOnPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.radiusPill,
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Bill'),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        children: [
          TrazoBillCard(
            title: 'Internet',
            payee: 'PTCL',
            amount: 'Rs. 5,000',
            dueDate: 'Due: 25 Nov',
            iconData: Icons.wifi,
            isUpcoming: true,
            onTap: () => context.push(AppRoutes.addBill),
          ),
          TrazoBillCard(
            title: 'Rent',
            payee: 'House Rent',
            amount: 'Rs. 15,000',
            dueDate: 'Due: 01 Dec',
            iconData: Icons.home_outlined,
            isUpcoming: true,
            onTap: () => context.push(AppRoutes.addBill),
          ),
          TrazoBillCard(
            title: 'University Fee',
            payee: 'Semester Fee',
            amount: 'Rs. 15,000',
            dueDate: 'Due: 10 Dec',
            iconData: Icons.school_outlined,
            isUpcoming: true,
            onTap: () => context.push(AppRoutes.addBill),
          ),
        ],
      ),
    );
  }
}
