import 'package:flutter/material.dart';

import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';

/// A PIN entry pad following the Trazo design system.
///
/// Displays [pinLength] dot indicators at the top (filled when entered)
/// and a 3×4 grid of circular number buttons (0-9) plus a backspace key.
///
/// Calls [onPinEntered] with the complete PIN string once all digits are
/// entered.
///
/// ```dart
/// TrazoPinPad(
///   onPinEntered: (pin) => _verifyPin(pin),
/// )
/// ```
class TrazoPinPad extends StatefulWidget {
  /// Creates a PIN pad.
  const TrazoPinPad({
    required this.onPinEntered,
    super.key,
    this.pinLength = 4,
    this.enabled = true,
  });

  /// Called when the user has entered all [pinLength] digits.
  final ValueChanged<String> onPinEntered;

  /// Number of PIN digits expected. Defaults to 4.
  final int pinLength;

  /// Whether digit and backspace buttons accept input.
  final bool enabled;

  @override
  State<TrazoPinPad> createState() => _TrazoPinPadState();
}

class _TrazoPinPadState extends State<TrazoPinPad> {
  String _entered = '';

  void _onDigitPressed(int digit) {
    if (!widget.enabled) return;
    if (_entered.length >= widget.pinLength) return;
    setState(() => _entered += digit.toString());
    if (_entered.length == widget.pinLength) {
      widget.onPinEntered(_entered);
    }
  }

  void _onBackspace() {
    if (!widget.enabled || _entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Dot indicators ──────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.pinLength, (i) {
            final filled = i < _entered.length;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: AppSpacing.pinDotSize,
                height: AppSpacing.pinDotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled ? AppColors.primaryGreen : Colors.transparent,
                  border: Border.all(
                    color:
                        filled ? AppColors.primaryGreen : AppColors.border,
                    width: 2,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.xxxl),

        // ── Number grid ─────────────────────────────────────────
        ..._buildRows(),
      ],
    );
  }

  /// Builds four rows of the keypad: `[1 2 3]`, `[4 5 6]`, `[7 8 9]`,
  /// `[_ 0 ⌫]`.
  List<Widget> _buildRows() {
    return [
      _buildRow([1, 2, 3]),
      const SizedBox(height: AppSpacing.lg),
      _buildRow([4, 5, 6]),
      const SizedBox(height: AppSpacing.lg),
      _buildRow([7, 8, 9]),
      const SizedBox(height: AppSpacing.lg),
      _buildBottomRow(),
    ];
  }

  Widget _buildRow(List<int> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: digits.map(_digitButton).toList(),
    );
  }

  Widget _buildBottomRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Empty spacer on the left.
        SizedBox(
          width: AppSpacing.pinButtonSize,
          height: AppSpacing.pinButtonSize,
        ),
        _digitButton(0),
        // Backspace button.
        SizedBox(
          width: AppSpacing.pinButtonSize,
          height: AppSpacing.pinButtonSize,
          child: IconButton(
            onPressed: _onBackspace,
            icon: const Icon(Icons.backspace_outlined, size: 24),
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _digitButton(int digit) {
    return SizedBox(
      width: AppSpacing.pinButtonSize,
      height: AppSpacing.pinButtonSize,
      child: ElevatedButton(
        onPressed: () => _onDigitPressed(digit),
        style: ElevatedButton.styleFrom(
          shape: const CircleBorder(),
          backgroundColor: AppColors.scaffoldBackground,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          padding: EdgeInsets.zero,
        ),
        child: Text(
          '$digit',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
