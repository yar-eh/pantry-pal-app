import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/pantry_theme.dart';
import '../../../../core/utils/expiration_utils.dart';
import '../../../../core/widgets/pantry_status_badge.dart';
import '../../data/models/food_item_model.dart';
import '../cubit/pantry_cubit.dart';
import '../cubit/pantry_state.dart';
import 'food_item_form_page.dart';

class FoodItemDetailPage extends StatelessWidget {
  const FoodItemDetailPage({super.key, required this.itemId});

  final String itemId;

  FoodItemModel? _findItem(PantryState state) {
    if (state is PantryLoaded) {
      for (final item in state.allItems) {
        if (item.id == itemId) return item;
      }
    }
    return null;
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    FoodItemModel item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Food Item?'),
          content: Text(
            'Are you sure you want to remove "${item.name}" from your pantry? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: PantryTheme.expiredText,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      final deleted = await context.read<PantryCubit>().deleteItem(item);
      if (deleted && context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PantryCubit, PantryState>(
      builder: (context, state) {
        final item = _findItem(state);

        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Item Details')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: PantryTheme.sageLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        size: 30,
                        color: PantryTheme.sagePrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'This pantry item is no longer available.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: PantryTheme.darkForest,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Back to Pantry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final status = ExpirationUtils.calculateStatus(item.expirationDate);
        final quantityFormatted = ExpirationUtils.formatQuantity(
          item.quantity,
          item.unit,
        );
        final trimmedPhoto = item.photoPath?.trim();
        final photoFile = (trimmedPhoto != null && trimmedPhoto.isNotEmpty)
            ? File(trimmedPhoto)
            : null;
        final hasPhoto = photoFile != null && photoFile.existsSync();

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Item Details',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                tooltip: 'Edit item',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => FoodItemFormPage(initialItem: item),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Delete item',
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: PantryTheme.expiredText,
                ),
                onPressed: () => _confirmAndDelete(context, item),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: PantryTheme.warmSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: PantryTheme.borderTone),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasPhoto) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: AspectRatio(
                          aspectRatio: 16 / 10,
                          child: Image.file(photoFile, fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: PantryTheme.cardSurface,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: PantryTheme.borderTone),
                          ),
                          child: Icon(
                            item.category.icon,
                            color: PantryTheme.sagePrimary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  color: PantryTheme.darkForest,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.category.label,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: PantryTheme.mutedSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        PantryStatusBadge(status: status),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: PantryTheme.cardSurface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: PantryTheme.borderTone),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.scale_outlined,
                                size: 15,
                                color: PantryTheme.sagePrimary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                quantityFormatted,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: PantryTheme.darkForest,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _DetailRow(
                        label: 'Quantity',
                        value: quantityFormatted,
                        icon: Icons.scale_outlined,
                      ),
                      const Divider(height: 22),
                      _DetailRow(
                        label: 'Expiration Date',
                        value: ExpirationUtils.formatDate(item.expirationDate),
                        icon: Icons.event_available_outlined,
                      ),
                      const Divider(height: 22),
                      _DetailRow(
                        label: 'Shelf Life Status',
                        value: ExpirationUtils.relativeExpirationSummary(
                          item.expirationDate,
                        ),
                        icon: Icons.timelapse_rounded,
                      ),
                      const Divider(height: 22),
                      _DetailRow(
                        label: 'Added On',
                        value: ExpirationUtils.formatDateTime(item.createdAt),
                        icon: Icons.add_circle_outline_rounded,
                      ),
                      const Divider(height: 22),
                      _DetailRow(
                        label: 'Last Updated',
                        value: ExpirationUtils.formatDateTime(item.updatedAt),
                        icon: Icons.update_rounded,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.notes_outlined,
                            size: 18,
                            color: PantryTheme.sagePrimary,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Notes',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: PantryTheme.darkForest,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.notes ?? 'No additional notes recorded.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: item.notes != null
                              ? PantryTheme.darkForest
                              : PantryTheme.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push<bool>(
                            MaterialPageRoute<bool>(
                              builder: (_) =>
                                  FoodItemFormPage(initialItem: item),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: () => _confirmAndDelete(context, item),
                        style: FilledButton.styleFrom(
                          backgroundColor: PantryTheme.expiredText,
                        ),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Delete'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: PantryTheme.sagePrimary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: PantryTheme.mutedSlate,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: PantryTheme.darkForest,
          ),
        ),
      ],
    );
  }
}
