import 'package:trazo/domain/models/category.dart';

/// Default [Category] objects seeded into the database on first launch.
///
/// Icon code-points are from the Material Icons font.
/// Colors are from the DESIGN_SPEC.md palette.
const List<Category> kDefaultCategories = [
  Category(
    name: 'Food',
    iconCodePoint: 0xe56c,  // Icons.restaurant
    colorHex: '#FFFFA726',  // orange accent
    isDefault: true,
  ),
  Category(
    name: 'Transport',
    iconCodePoint: 0xe531,  // Icons.directions_car
    colorHex: '#FF29B6F6',  // light blue
    isDefault: true,
  ),
  Category(
    name: 'Bills',
    iconCodePoint: 0xe227,  // Icons.receipt
    colorHex: '#FF2E7D32',  // primary green
    isDefault: true,
  ),
  Category(
    name: 'Shopping',
    iconCodePoint: 0xe8cc,  // Icons.shopping_cart
    colorHex: '#FF7E57C2',  // deep purple
    isDefault: true,
  ),
  Category(
    name: 'Health',
    iconCodePoint: 0xe548,  // Icons.local_hospital
    colorHex: '#FFE53935',  // red
    isDefault: true,
  ),
  Category(
    name: 'Education',
    iconCodePoint: 0xe80c,  // Icons.school
    colorHex: '#FF66BB6A',  // light green
    isDefault: true,
  ),
  Category(
    name: 'Entertainment',
    iconCodePoint: 0xe54c,  // Icons.movie
    colorHex: '#FFFF7043',  // deep orange
    isDefault: true,
  ),
  Category(
    name: 'Other',
    iconCodePoint: 0xe8ef,  // Icons.more_horiz
    colorHex: '#FF90A4AE',  // blue grey
    isDefault: true,
  ),
];
