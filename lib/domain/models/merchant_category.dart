/// Maps a normalised merchant name to a [Category] id.
///
/// This table stores the user's categorisation corrections so that the next
/// import from the same merchant is auto-assigned the right category.
class MerchantCategory {
  const MerchantCategory({
    required this.merchant,
    required this.categoryId,
  });

  /// Lowercased, stripped merchant name used as a lookup key.
  final String merchant;

  /// The category the user assigned to this merchant.
  final int categoryId;

  factory MerchantCategory.fromMap(Map<String, dynamic> map) {
    return MerchantCategory(
      merchant: map['merchant'] as String,
      categoryId: map['category_id'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'merchant': merchant,
      'category_id': categoryId,
    };
  }

  @override
  String toString() =>
      'MerchantCategory(merchant: $merchant, categoryId: $categoryId)';
}
