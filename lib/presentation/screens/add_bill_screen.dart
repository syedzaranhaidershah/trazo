import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/trazo_button.dart';
import 'package:trazo/presentation/widgets/trazo_input_field.dart';

/// 13. Add Bill screen for creating a recurring or one-time bill.
class AddBillScreen extends StatefulWidget {
  const AddBillScreen({super.key});

  @override
  State<AddBillScreen> createState() => _AddBillScreenState();
}

class _AddBillScreenState extends State<AddBillScreen> {
  final _titleController = TextEditingController(text: 'Internet');
  final _payeeController = TextEditingController(text: 'PTCL');
  final _amountController = TextEditingController(text: '3,000');
  final _dueDateController = TextEditingController(text: '25 Nov 2026');
  String _recurrence = 'Monthly';
  bool _reminderEnabled = true;

  @override
  void dispose() {
    _titleController.dispose();
    _payeeController.dispose();
    _amountController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Add Bill'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrazoInputField(
              label: 'Title',
              controller: _titleController,
            ),
            const SizedBox(height: AppSpacing.md),
            TrazoInputField(
              label: 'Payee',
              controller: _payeeController,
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
              label: 'Due Date',
              controller: _dueDateController,
              suffixIcon: Icons.calendar_today_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _recurrence,
              decoration: InputDecoration(
                labelText: 'Recurrence',
                border: OutlineInputBorder(
                  borderRadius: AppSpacing.radiusMd,
                ),
              ),
              items: const ['One-time', 'Weekly', 'Monthly', 'Yearly']
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _recurrence = v);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Reminder', style: AppTextStyles.bodyLarge),
              value: _reminderEnabled,
              activeThumbColor: AppColors.primaryGreen,
              onChanged: (v) => setState(() => _reminderEnabled = v),
            ),
            const SizedBox(height: AppSpacing.xxl),
            TrazoButton(
              label: 'Save Bill',
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
