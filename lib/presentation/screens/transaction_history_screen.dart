import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/transaction_list_tile.dart';
import 'package:trazo/presentation/widgets/trazo_chip.dart';
import 'package:trazo/presentation/widgets/trazo_search_bar.dart';

/// 06. Transaction History screen with search, category filter chips,
/// month grouping, and quick link to Import Screenshot.
class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String _selectedCategory = 'All';
  String _query = '';

  static const _categories = ['All', 'Food', 'Transport', 'Utilities'];

  static const _novemberTx = [
    (
      id: 'tx-1',
      title: 'Food',
      subtitle: 'Pizza Hut',
      amount: 'Rs 1,250',
      date: '24 Nov',
      icon: Icons.local_pizza_outlined,
      color: Color(0xFFFFF3E0),
      category: 'Food',
    ),
    (
      id: 'tx-2',
      title: 'Transport',
      subtitle: 'Careem',
      amount: 'Rs 650',
      date: '23 Nov',
      icon: Icons.directions_car_outlined,
      color: Color(0xFFE3F2FD),
      category: 'Transport',
    ),
    (
      id: 'tx-3',
      title: 'Utilities',
      subtitle: 'K-Electric',
      amount: 'Rs 4,250',
      date: '22 Nov',
      icon: Icons.bolt,
      color: Color(0xFFFFFDE7),
      category: 'Utilities',
    ),
  ];

  static const _octoberTx = [
    (
      id: 'tx-4',
      title: 'Shopping',
      subtitle: 'Daraz',
      amount: 'Rs 2,430',
      date: '31 Oct',
      icon: Icons.shopping_cart_outlined,
      color: Color(0xFFE8F5E9),
      category: 'Shopping',
    ),
  ];

  bool _matchesFilter(String category, String title, String subtitle) {
    final matchesCat =
        _selectedCategory == 'All' || category == _selectedCategory;
    final q = _query.trim().toLowerCase();
    final matchesQuery =
        q.isEmpty ||
        title.toLowerCase().contains(q) ||
        subtitle.toLowerCase().contains(q);
    return matchesCat && matchesQuery;
  }

  @override
  Widget build(BuildContext context) {
    final novFiltered = _novemberTx
        .where((t) => _matchesFilter(t.category, t.title, t.subtitle))
        .toList();
    final octFiltered = _octoberTx
        .where((t) => _matchesFilter(t.category, t.title, t.subtitle))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text('Transactions', style: AppTextStyles.headingMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.document_scanner_outlined),
            tooltip: 'Import Screenshot',
            onPressed: () => context.push(AppRoutes.importScreenshot),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: TrazoSearchBar(
              hint: 'Search transactions...',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: _categories
                  .map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: TrazoChip(
                        label: cat,
                        isSelected: _selectedCategory == cat,
                        onTap: () => setState(() => _selectedCategory = cat),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          if (novFiltered.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Text(
                'November 2026',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ...novFiltered.map(
              (tx) => TrazoTransactionTile(
                title: tx.title,
                subtitle: tx.subtitle,
                amount: tx.amount,
                date: tx.date,
                categoryIcon: tx.icon,
                categoryColor: tx.color,
                onTap: () => context.push('/transaction/${tx.id}'),
              ),
            ),
          ],
          if (octFiltered.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Text(
                'October 2026',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ...octFiltered.map(
              (tx) => TrazoTransactionTile(
                title: tx.title,
                subtitle: tx.subtitle,
                amount: tx.amount,
                date: tx.date,
                categoryIcon: tx.icon,
                categoryColor: tx.color,
                onTap: () => context.push('/transaction/${tx.id}'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
