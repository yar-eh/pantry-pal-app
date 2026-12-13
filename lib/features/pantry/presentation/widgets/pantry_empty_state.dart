import 'package:flutter/material.dart';

import '../../../../core/theme/pantry_theme.dart';

class PantryEmptyState extends StatelessWidget {
  const PantryEmptyState({
    super.key,
    required this.isFilteredEmpty,
    required this.onAddItem,
    required this.onClearFilters,
  });

  final bool isFilteredEmpty;
  final VoidCallback onAddItem;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: PantryTheme.sageLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isFilteredEmpty
                    ? Icons.search_off_rounded
                    : Icons.kitchen_outlined,
                size: 34,
                color: PantryTheme.sagePrimary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              isFilteredEmpty
                  ? 'No matching pantry items'
                  : 'Your pantry is empty',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: PantryTheme.darkForest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isFilteredEmpty
                  ? 'Try adjusting your search query or category and expiration filters.'
                  : 'Add groceries, staples, and perishables to track quantities and expiration dates offline.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: PantryTheme.mutedSlate,
              ),
            ),
            if (isFilteredEmpty) ...[
              const SizedBox(height: 22),
              OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.filter_alt_off_rounded),
                label: const Text('Reset Filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
