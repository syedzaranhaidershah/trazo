/// User preferences and app configuration stored in the local database.
class AppSettings {
  const AppSettings({
    this.autoLockMinutes = 1,
    this.currency = 'PKR',
    this.biometricEnabled = true,
    this.remindersEnabled = true,
  });

  /// Auto-lock timeout in minutes. 0 = lock immediately on background.
  final int autoLockMinutes;

  /// ISO 4217 currency code (e.g. 'PKR', 'USD').
  final String currency;

  /// Whether biometric unlock is enabled (falls back to PIN if false).
  final bool biometricEnabled;

  /// Whether bill-due reminder notifications are enabled globally.
  final bool remindersEnabled;

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      autoLockMinutes: map['auto_lock_minutes'] as int? ?? 1,
      currency: map['currency'] as String? ?? 'PKR',
      biometricEnabled: (map['biometric_enabled'] as int? ?? 1) == 1,
      remindersEnabled: (map['reminders_enabled'] as int? ?? 1) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'auto_lock_minutes': autoLockMinutes,
      'currency': currency,
      'biometric_enabled': biometricEnabled ? 1 : 0,
      'reminders_enabled': remindersEnabled ? 1 : 0,
    };
  }

  AppSettings copyWith({
    int? autoLockMinutes,
    String? currency,
    bool? biometricEnabled,
    bool? remindersEnabled,
  }) {
    return AppSettings(
      autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
      currency: currency ?? this.currency,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    );
  }

  @override
  String toString() =>
      'AppSettings(currency: $currency, autoLockMinutes: $autoLockMinutes)';
}
