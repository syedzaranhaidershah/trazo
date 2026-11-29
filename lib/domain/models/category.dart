/// A transaction category used to classify payments.
///
/// Eight default categories are seeded on first launch.
/// Users can add custom categories; default ones should not be deleted.
class Category {
  const Category({
    this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorHex,
    this.isDefault = false,
  });

  final int? id;

  /// Display name (e.g. 'Food', 'Transport').
  final String name;

  /// Unicode code point of the Material icon (stored as int in SQLite).
  final int iconCodePoint;

  /// ARGB hex color string (e.g. '#FFFFA726').
  final String colorHex;

  /// Whether this category was seeded by the app and cannot be deleted.
  final bool isDefault;

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      iconCodePoint: map['icon'] as int,
      colorHex: map['color'] as String,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'icon': iconCodePoint,
      'color': colorHex,
      'is_default': isDefault ? 1 : 0,
    };
  }

  Category copyWith({
    int? id,
    String? name,
    int? iconCodePoint,
    String? colorHex,
    bool? isDefault,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  String toString() => 'Category(id: $id, name: $name)';
}
