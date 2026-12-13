import 'package:flutter/material.dart';

import '../../../../core/theme/pantry_theme.dart';
import '../../../../core/utils/expiration_utils.dart';
import '../../data/models/food_item_model.dart';

class FilterBarSection extends StatelessWidget {
  const FilterBarSection({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.selectedCategory,
    required this.selectedStatus,
    required this.hasActiveFilters,
    required this.onSearchChanged,
    required this.onCategorySelected,
    required this.onStatusSelected,
    required this.onClearFilters,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final FoodCategory? selectedCategory;
  final ExpirationStatus? selectedStatus;
  final bool hasActiveFilters;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<FoodCategory?> onCategorySelected;
  final ValueChanged<ExpirationStatus?> onStatusSelected;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: searchController,
          onChanged: onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search food items by name...',
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: PantryTheme.mutedSlate,
            ),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      searchController.clear();
                      onSearchChanged('');
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _StatusFilterChip(
                label: 'All Statuses',
                isSelected: selectedStatus == null,
                onSelected: () => onStatusSelected(null),
              ),
              const SizedBox(width: 8),
              ...ExpirationStatus.values.map(
                (status) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _StatusFilterChip(
                    label: status.label,
                    icon: status.icon,
                    accentColor: status.foregroundColor,
                    isSelected: selectedStatus == status,
                    onSelected: () => onStatusSelected(status),
                  ),
                ),
              ),
              if (hasActiveFilters)
                TextButton.icon(
                  onPressed: () {
                    searchController.clear();
                    onClearFilters();
                  },
                  icon: const Icon(Icons.filter_alt_off_rounded, size: 17),
                  label: const Text('Clear Filters'),
                  style: TextButton.styleFrom(
                    foregroundColor: PantryTheme.darkForest,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All Categories'),
                selected: selectedCategory == null,
                onSelected: (_) => onCategorySelected(null),
              ),
              const SizedBox(width: 8),
              ...FoodCategory.values.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(
                      category.icon,
                      size: 16,
                      color: PantryTheme.darkForest,
                    ),
                    label: Text(category.label),
                    selected: selectedCategory == category,
                    onSelected: (selected) {
                      onCategorySelected(selected ? category : null);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusFilterChip extends StatelessWidget {
  const _StatusFilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
    this.icon,
    this.accentColor = PantryTheme.darkForest,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;
  final IconData? icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      avatar: icon != null
          ? Icon(
              icon,
              size: 16,
              color: isSelected ? accentColor : PantryTheme.mutedSlate,
            )
          : null,
      selected: isSelected,
      onSelected: (_) => onSelected(),
    );
  }
}
