import 'package:flutter/material.dart';

import '../../../../core/theme/pantry_theme.dart';
import '../../../../core/utils/expiration_utils.dart';

class SummaryMetricsGrid extends StatelessWidget {
  const SummaryMetricsGrid({
    super.key,
    required this.totalCount,
    required this.expiringSoonCount,
    required this.expiredCount,
    required this.freshCount,
    required this.selectedStatus,
    required this.onSelectStatus,
  });

  final int totalCount;
  final int expiringSoonCount;
  final int expiredCount;
  final int freshCount;
  final ExpirationStatus? selectedStatus;
  final ValueChanged<ExpirationStatus?> onSelectStatus;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;
        final crossAxisCount = isWide ? 4 : 2;
        const spacing = 10.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (crossAxisCount - 1))) /
            crossAxisCount;

        final cards = <_MetricCardData>[
          _MetricCardData(
            label: 'Total Items',
            value: totalCount,
            icon: Icons.kitchen_outlined,
            accentColor: PantryTheme.darkForest,
            tintColor: PantryTheme.sageLight,
            isSelected: selectedStatus == null,
            onTap: () => onSelectStatus(null),
          ),
          _MetricCardData(
            label: 'Expiring Soon',
            value: expiringSoonCount,
            icon: Icons.schedule_rounded,
            accentColor: PantryTheme.soonText,
            tintColor: PantryTheme.soonBg,
            isSelected: selectedStatus == ExpirationStatus.expiringSoon,
            onTap: () => onSelectStatus(ExpirationStatus.expiringSoon),
          ),
          _MetricCardData(
            label: 'Expired',
            value: expiredCount,
            icon: Icons.event_busy_rounded,
            accentColor: PantryTheme.expiredText,
            tintColor: PantryTheme.expiredBg,
            isSelected: selectedStatus == ExpirationStatus.expired,
            onTap: () => onSelectStatus(ExpirationStatus.expired),
          ),
          _MetricCardData(
            label: 'Fresh',
            value: freshCount,
            icon: Icons.eco_rounded,
            accentColor: PantryTheme.freshText,
            tintColor: PantryTheme.freshBg,
            isSelected: selectedStatus == ExpirationStatus.fresh,
            onTap: () => onSelectStatus(ExpirationStatus.fresh),
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map(
                (data) => SizedBox(
                  width: itemWidth,
                  child: _MetricTile(data: data),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}

class _MetricCardData {
  const _MetricCardData({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.tintColor,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color accentColor;
  final Color tintColor;
  final bool isSelected;
  final VoidCallback onTap;
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.data});

  final _MetricCardData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: data.tintColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: data.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: data.isSelected
                  ? data.accentColor
                  : data.accentColor.withValues(alpha: 0.25),
              width: data.isSelected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: PantryTheme.cardSurface.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(data.icon, color: data.accentColor, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.value.toString(),
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: data.accentColor,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      data.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: PantryTheme.darkForest,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
