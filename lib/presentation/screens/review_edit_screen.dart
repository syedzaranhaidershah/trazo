import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/confidence_banner.dart';
import 'package:trazo/presentation/widgets/trazo_button.dart';
import 'package:trazo/presentation/widgets/trazo_input_field.dart';

/// 09. Review & Edit screen where the user verifies OCR-extracted fields
/// before saving.
class ReviewEditScreen extends StatefulWidget {
  const ReviewEditScreen({super.key});

  @override
  State<ReviewEditScreen> createState() => _ReviewEditScreenState();
}

class _ReviewEditScreenState extends State<ReviewEditScreen> {
  final _merchantController = TextEditingController(text: 'K-Electric');
  final _amountController = TextEditingController(text: '4,250');
  final _dateController = TextEditingController(text: '23 Nov 2026');
  final _refController = TextEditingController(text: 'KE-7846332');
  String _category = 'Utilities';

  static const _categories = [
    'Utilities',
    'Food',
    'Transport',
    'Shopping',
    'Health',
    'Education',
    'Entertainment',
    'Other',
  ];

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    _refController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Review Transaction'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Receipt thumbnail + merchant banner
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBackground,
                borderRadius: AppSpacing.radiusMd,
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppSpacing.radiusSm,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.receipt_outlined,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Text('K-ELECTRIC', style: AppTextStyles.titleLarge),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            TrazoInputField(
              label: 'Merchant',
              controller: _merchantController,
            ),
            const SizedBox(height: AppSpacing.md),
            TrazoInputField(
              label: 'Amount',
              controller: _amountController,
              prefixText: 'Rs. ',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.md),
            TrazoInputField(
              label: 'Date',
              controller: _dateController,
              suffixIcon: Icons.calendar_today_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
            TrazoInputField(
              label: 'Reference ID',
              controller: _refController,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(
                  borderRadius: AppSpacing.radiusMd,
                ),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: AppSpacing.lg),

            const TrazoConfidenceBanner(
              message: 'Low confidence. Please confirm.',
              level: ConfidenceLevel.low,
            ),
            const SizedBox(height: AppSpacing.lg),

            TrazoButton(
              label: 'Confirm & Save',
              onPressed: () => context.push('/transaction/${_refController.text}'),
            ),
          ],
        ),
      ),
    );
  }
}
