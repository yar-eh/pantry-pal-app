import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/pantry_constants.dart';
import '../../../../core/theme/pantry_theme.dart';
import '../../data/models/food_item_model.dart';
import '../cubit/pantry_cubit.dart';
import '../cubit/pantry_state.dart';
import '../widgets/filter_bar_section.dart';
import '../widgets/food_item_card.dart';
import '../widgets/pantry_empty_state.dart';
import '../widgets/summary_metrics_grid.dart';
import 'categories_grid_page.dart';
import 'food_item_detail_page.dart';
import 'food_item_form_page.dart';

class PantryDashboardPage extends StatefulWidget {
  const PantryDashboardPage({super.key});

  @override
  State<PantryDashboardPage> createState() => _PantryDashboardPageState();
}

class _PantryDashboardPageState extends State<PantryDashboardPage> {
  late final TextEditingController _searchController;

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

  Future<void> _openAddItemForm(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const FoodItemFormPage()),
    );
  }

  Future<void> _openCategoriesPage(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const CategoriesGridPage()),
    );
  }

  Future<void> _openItemDetails(
    BuildContext context,
    FoodItemModel item,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FoodItemDetailPage(itemId: item.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PantryCubit, PantryState>(
      listener: (context, state) {
        String? message;
        if (state is PantryLoaded && state.feedbackMessage != null) {
          message = state.feedbackMessage;
        } else if (state is PantryEmpty && state.feedbackMessage != null) {
          message = state.feedbackMessage;
        }

        if (message != null && mounted) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(message),
                behavior: SnackBarBehavior.floating,
              ),
            );
          context.read<PantryCubit>().consumeFeedback();
        }
      },
      builder: (context, state) {
        final cubit = context.read<PantryCubit>();

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 72,
            titleSpacing: 20,
            title: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: PantryTheme.sageLight,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: PantryTheme.borderTone),
                  ),
                  child: const Icon(
                    Icons.kitchen_rounded,
                    color: PantryTheme.sagePrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        PantryConstants.appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: PantryTheme.darkForest,
                          letterSpacing: -0.35,
                        ),
                      ),
                      Text(
                        PantryConstants.appTagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: PantryTheme.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: OutlinedButton.icon(
                  onPressed: () => _openCategoriesPage(context),
                  icon: const Icon(Icons.grid_view_rounded, size: 18),
                  label: const Text('Categories'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PantryTheme.darkForest,
                    backgroundColor: PantryTheme.cardSurface,
                    side: const BorderSide(color: PantryTheme.borderTone),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddItemForm(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Food'),
          ),
          body: RefreshIndicator(
            color: PantryTheme.sagePrimary,
            onRefresh: () => cubit.loadItems(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: PantryTheme.warmSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: PantryTheme.borderTone),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Pantry Overview',
                                      style: TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w800,
                                        color: PantryTheme.darkForest,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      state.totalCount == 0
                                          ? 'Ready to track your kitchen stock'
                                          : 'Tap any status card to filter • Sorted by soonest expiry',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: PantryTheme.mutedSlate,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: PantryTheme.cardSurface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: PantryTheme.borderTone,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_user_outlined,
                                      size: 14,
                                      color: PantryTheme.sagePrimary,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'AES-256 Local',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: PantryTheme.darkForest,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SummaryMetricsGrid(
                            totalCount: state.totalCount,
                            expiringSoonCount: state.expiringSoonCount,
                            expiredCount: state.expiredCount,
                            freshCount: state.freshCount,
                            selectedStatus: state.selectedStatus,
                            onSelectStatus: cubit.toggleStatusFilter,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: FilterBarSection(
                      searchController: _searchController,
                      searchQuery: state.searchQuery,
                      selectedCategory: state.selectedCategory,
                      selectedStatus: state.selectedStatus,
                      hasActiveFilters: state.hasActiveFilters,
                      onSearchChanged: cubit.updateSearchQuery,
                      onCategorySelected: cubit.selectCategory,
                      onStatusSelected: cubit.toggleStatusFilter,
                      onClearFilters: cubit.clearFilters,
                    ),
                  ),
                ),
                if (state is PantryLoaded)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Text(
                            state.hasActiveFilters
                                ? 'Filtered Items (${state.items.length})'
                                : 'Pantry Inventory (${state.items.length})',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: PantryTheme.darkForest,
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'Soonest first',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: PantryTheme.mutedSlate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (state is PantryInitial || state is PantryLoading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: PantryTheme.sagePrimary,
                      ),
                    ),
                  )
                else if (state is PantryError)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: PantryTheme.cardSurface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: PantryTheme.borderTone),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: const BoxDecoration(
                                  color: PantryTheme.expiredBg,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.error_outline_rounded,
                                  size: 28,
                                  color: PantryTheme.expiredText,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                state.message,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: PantryTheme.darkForest,
                                ),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: () => cubit.loadItems(),
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                else if (state is PantryEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: PantryEmptyState(
                      isFilteredEmpty: state.isFilteredEmpty,
                      onAddItem: () => _openAddItemForm(context),
                      onClearFilters: () {
                        _searchController.clear();
                        cubit.clearFilters();
                      },
                    ),
                  )
                else if (state is PantryLoaded)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    sliver: SliverList.separated(
                      itemCount: state.items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = state.items[index];
                        return FoodItemCard(
                          item: item,
                          onTap: () => _openItemDetails(context, item),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
