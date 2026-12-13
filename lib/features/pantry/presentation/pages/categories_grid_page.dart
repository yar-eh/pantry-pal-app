import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/pantry_theme.dart';
import '../../data/models/food_item_model.dart';
import '../cubit/pantry_cubit.dart';
import '../cubit/pantry_state.dart';
import 'category_items_page.dart';

class CategoriesGridPage extends StatelessWidget {
  const CategoriesGridPage({super.key});

  Map<FoodCategory, int> _countsFromState(PantryState state) {
    final counts = <FoodCategory, int>{
      for (final category in FoodCategory.values) category: 0,
    };
    if (state is PantryLoaded) {
      for (final item in state.allItems) {
        counts[item.category] = (counts[item.category] ?? 0) + 1;
      }
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PantryCubit, PantryState>(
      builder: (context, state) {
        final counts = _countsFromState(state);

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Food Categories',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
            itemCount: FoodCategory.values.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 18,
              crossAxisSpacing: 18,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              final category = FoodCategory.values[index];
              final itemCount = counts[category] ?? 0;

              return Material(
                color: PantryTheme.soonBg,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => CategoryItemsPage(category: category),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: PantryTheme.soonText.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: PantryTheme.cardSurface.withValues(
                              alpha: 0.8,
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            category.icon,
                            size: 60,
                            color: PantryTheme.soonText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          category.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: PantryTheme.darkForest,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          itemCount == 1 ? '1 item' : '$itemCount items',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: PantryTheme.soonText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
