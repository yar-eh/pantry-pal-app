import 'package:flutter/material.dart';

import '../../../../core/theme/pantry_theme.dart';
import '../../../../core/utils/expiration_utils.dart';
import '../../../../core/widgets/pantry_status_badge.dart';
import '../../data/models/food_item_model.dart';
import 'food_photo_thumbnail.dart';

class FoodItemCard extends StatelessWidget {
  const FoodItemCard({super.key, required this.item, required this.onTap});

  final FoodItemModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = ExpirationUtils.calculateStatus(item.expirationDate);
    final quantityText = ExpirationUtils.formatQuantity(
      item.quantity,
      item.unit,
    );
    final dateText = ExpirationUtils.formatDate(item.expirationDate);
    final relativeText = ExpirationUtils.relativeExpirationSummary(
      item.expirationDate,
    );

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FoodPhotoThumbnail(
                photoPath: item.photoPath,
                fallbackIcon: item.category.icon,
                size: 56,
                borderRadius: 14,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: PantryTheme.darkForest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        PantryStatusBadge(status: status, compact: true),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        _MetaLabel(
                          icon: Icons.label_outline_rounded,
                          text: item.category.label,
                        ),
                        _MetaLabel(
                          icon: Icons.scale_outlined,
                          text: quantityText,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: PantryTheme.mutedSlate,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '$dateText · $relativeText',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: status == ExpirationStatus.expired
                                  ? PantryTheme.expiredText
                                  : PantryTheme.mutedSlate,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: PantryTheme.mutedSlate,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaLabel extends StatelessWidget {
  const _MetaLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: PantryTheme.sagePrimary),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: PantryTheme.darkForest,
          ),
        ),
      ],
    );
  }
}
