import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/pantry_theme.dart';
import '../../../../core/utils/expiration_utils.dart';
import '../../data/models/food_item_model.dart';
import '../cubit/pantry_cubit.dart';
import '../cubit/pantry_state.dart';
import '../widgets/food_item_card.dart';
import 'food_item_detail_page.dart';
import 'food_item_form_page.dart';

class CategoryItemsPage extends StatefulWidget {
  const CategoryItemsPage({super.key, required this.category});

  final FoodCategory category;

  @override
  State<CategoryItemsPage> createState() => _CategoryItemsPageState();
}

class _CategoryItemsPageState extends State<CategoryItemsPage> {
  late final TextEditingController _searchController;
  String _searchQuery = '';
  ExpirationStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FoodItemModel> _extractCategoryItems(PantryState state) {
    if (state is! PantryLoaded) return const <FoodItemModel>[];

    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final filtered = state.allItems
        .where((item) {
          if (item.category != widget.category) return false;

          final matchesSearch =
              normalizedQuery.isEmpty ||
              item.name.toLowerCase().contains(normalizedQuery);
          if (!matchesSearch) return false;

          if (_selectedStatus != null) {
            final itemStatus = ExpirationUtils.calculateStatus(
              item.expirationDate,
            );
            if (itemStatus != _selectedStatus) return false;
          }

          return true;
        })
        .toList(growable: false);

    return filtered;
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedStatus = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasLocalFilters =
        _searchQuery.trim().isNotEmpty || _selectedStatus != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category.label,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(builder: (_) => const FoodItemFormPage()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Food'),
      ),
      body: BlocBuilder<PantryCubit, PantryState>(
        builder: (context, state) {
          final items = _extractCategoryItems(state);

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                decoration: const BoxDecoration(
                  color: PantryTheme.warmSurface,
                  border: Border(
                    bottom: BorderSide(color: PantryTheme.borderTone),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search in ${widget.category.label}...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: PantryTheme.mutedSlate,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _searchQuery = '';
                                  });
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
                          ChoiceChip(
                            label: const Text('All Statuses'),
                            selected: _selectedStatus == null,
                            onSelected: (_) {
                              setState(() {
                                _selectedStatus = null;
                              });
                            },
                          ),
                          const SizedBox(width: 8),
                          ...ExpirationStatus.values.map(
                            (status) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                avatar: Icon(
                                  status.icon,
                                  size: 16,
                                  color: status.foregroundColor,
                                ),
                                label: Text(status.label),
                                selected: _selectedStatus == status,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedStatus = selected ? status : null;
                                  });
                                },
                              ),
                            ),
                          ),
                          if (hasLocalFilters)
                            TextButton.icon(
                              onPressed: _resetFilters,
                              icon: const Icon(
                                Icons.filter_alt_off_rounded,
                                size: 17,
                              ),
                              label: const Text('Clear'),
                              style: TextButton.styleFrom(
                                foregroundColor: PantryTheme.darkForest,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
                child: Row(
                  children: [
                    Text(
                      '${items.length} ${items.length == 1 ? 'Item' : 'Items'}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: PantryTheme.darkForest,
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'Sorted by soonest expiry',
                      style: TextStyle(
                        fontSize: 12,
                        color: PantryTheme.mutedSlate,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 68,
                                height: 68,
                                decoration: const BoxDecoration(
                                  color: PantryTheme.sageLight,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  widget.category.icon,
                                  size: 32,
                                  color: PantryTheme.sagePrimary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                hasLocalFilters
                                    ? 'No matching items in ${widget.category.label}'
                                    : 'No items in ${widget.category.label}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: PantryTheme.darkForest,
                                ),
                              ),
                              if (hasLocalFilters) ...[
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  onPressed: _resetFilters,
                                  icon: const Icon(
                                    Icons.filter_alt_off_rounded,
                                  ),
                                  label: const Text('Reset Filters'),
                                ),
                              ],
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return FoodItemCard(
                            item: item,
                            onTap: () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      FoodItemDetailPage(itemId: item.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
