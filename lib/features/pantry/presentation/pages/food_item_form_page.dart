import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/pantry_constants.dart';
import '../../../../core/theme/pantry_theme.dart';
import '../../../../core/utils/expiration_utils.dart';
import '../../data/models/food_item_model.dart';
import '../cubit/pantry_cubit.dart';

class FoodItemFormPage extends StatefulWidget {
  const FoodItemFormPage({super.key, this.initialItem});

  final FoodItemModel? initialItem;

  bool get isEditing => initialItem != null;

  @override
  State<FoodItemFormPage> createState() => _FoodItemFormPageState();
}

class _FoodItemFormPageState extends State<FoodItemFormPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _notesController;

  late FoodCategory _selectedCategory;
  late String _selectedUnit;
  late DateTime _selectedExpirationDate;
  String? _photoPath;
  bool _removePhoto = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item != null
          ? (item.quantity == item.quantity.roundToDouble()
                ? item.quantity.toInt().toString()
                : item.quantity.toString())
          : '1',
    );
    _notesController = TextEditingController(text: item?.notes ?? '');
    _selectedCategory = item?.category ?? FoodCategory.fruitsAndVegetables;

    final existingUnit = item?.unit ?? PantryConstants.defaultUnits.first;
    _selectedUnit = PantryConstants.defaultUnits.contains(existingUnit)
        ? existingUnit
        : PantryConstants.defaultUnits.first;
    if (item != null && !PantryConstants.defaultUnits.contains(existingUnit)) {
      _selectedUnit = existingUnit;
    }

    _selectedExpirationDate = ExpirationUtils.normalizeDate(
      item?.expirationDate ?? DateTime.now().add(const Duration(days: 7)),
    );
    _photoPath = item?.photoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPhotoFromGallery() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() {
          _photoPath = picked.path;
          _removePhoto = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Unable to open gallery: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  void _clearSelectedPhoto() {
    setState(() {
      _photoPath = null;
      _removePhoto = true;
    });
  }

  Future<void> _pickExpirationDate() async {
    final now = ExpirationUtils.normalizeDate(DateTime.now());
    final firstDate = _selectedExpirationDate.isBefore(now)
        ? _selectedExpirationDate
        : now.subtract(const Duration(days: 365));
    final lastDate = now.add(const Duration(days: 365 * 5));

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpirationDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedExpirationDate = ExpirationUtils.normalizeDate(picked);
      });
    }
  }

  void _applyQuickDateOffset(int daysFromToday) {
    final target = ExpirationUtils.normalizeDate(
      DateTime.now().add(Duration(days: daysFromToday)),
    );
    setState(() {
      _selectedExpirationDate = target;
    });
  }

  Future<void> _submitForm() async {
    if (_isSaving) return;
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final parsedQuantity = double.tryParse(_quantityController.text.trim());
    if (parsedQuantity == null ||
        !parsedQuantity.isFinite ||
        parsedQuantity <= 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid quantity greater than 0.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final cubit = context.read<PantryCubit>();
    final bool success;

    if (widget.isEditing) {
      success = await cubit.updateItem(
        existingItem: widget.initialItem!,
        name: _nameController.text,
        category: _selectedCategory,
        quantity: parsedQuantity,
        unit: _selectedUnit,
        expirationDate: _selectedExpirationDate,
        photoPath: _photoPath,
        removePhoto: _removePhoto,
        notes: _notesController.text,
      );
    } else {
      success = await cubit.addItem(
        name: _nameController.text,
        category: _selectedCategory,
        quantity: parsedQuantity,
        unit: _selectedUnit,
        expirationDate: _selectedExpirationDate,
        photoPath: _photoPath,
        notes: _notesController.text,
      );
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not save pantry item. Please check inputs.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final unitOptions = <String>{
      ...PantryConstants.defaultUnits,
      _selectedUnit,
    }.toList(growable: false);

    final previewStatus = ExpirationUtils.calculateStatus(
      _selectedExpirationDate,
    );
    final previewRelative = ExpirationUtils.relativeExpirationSummary(
      _selectedExpirationDate,
    );

    final hasPhoto =
        _photoPath != null &&
        _photoPath!.trim().isNotEmpty &&
        File(_photoPath!.trim()).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Food Item' : 'Add Food Item',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _FormSectionCard(
              title: 'Food Photo',
              subtitle: 'Upload a photo from your gallery',
              icon: Icons.photo_library_outlined,
              children: [
                if (hasPhoto) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.file(
                        File(_photoPath!.trim()),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickPhotoFromGallery,
                          icon: const Icon(
                            Icons.photo_library_outlined,
                            size: 18,
                          ),
                          label: const Text('Choose from Gallery'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: _clearSelectedPhoto,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: PantryTheme.expiredText,
                        ),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                        ),
                        label: const Text('Remove'),
                      ),
                    ],
                  ),
                ] else
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _pickPhotoFromGallery,
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Upload from Gallery'),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _FormSectionCard(
              title: 'Basic Information',
              subtitle: 'Name and pantry category for easy filtering',
              icon: Icons.restaurant_outlined,
              children: [
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Food Name *',
                    hintText: 'e.g., Organic Baby Spinach, Greek Yogurt',
                    prefixIcon: Icon(Icons.edit_note_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Food name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<FoodCategory>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category *',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: FoodCategory.values
                      .map(
                        (category) => DropdownMenuItem<FoodCategory>(
                          value: category,
                          child: Row(
                            children: [
                              Icon(
                                category.icon,
                                size: 18,
                                color: PantryTheme.sagePrimary,
                              ),
                              const SizedBox(width: 10),
                              Text(category.label),
                            ],
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            _FormSectionCard(
              title: 'Quantity & Unit',
              subtitle: 'Enter how much stock you currently have',
              icon: Icons.scale_outlined,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _quantityController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Quantity *',
                          hintText: '1',
                          prefixIcon: Icon(Icons.numbers_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Quantity is required';
                          }
                          final parsed = double.tryParse(value.trim());
                          if (parsed == null ||
                              !parsed.isFinite ||
                              parsed <= 0) {
                            return 'Enter > 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedUnit,
                        decoration: const InputDecoration(labelText: 'Unit *'),
                        items: unitOptions
                            .map(
                              (unit) => DropdownMenuItem<String>(
                                value: unit,
                                child: Text(unit),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedUnit = value;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            _FormSectionCard(
              title: 'Expiration Date',
              subtitle: 'Pick a date or use a quick shortcut',
              icon: Icons.event_available_outlined,
              children: [
                InkWell(
                  onTap: _pickExpirationDate,
                  borderRadius: BorderRadius.circular(14),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Expiration Date *',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                      suffixIcon: Icon(Icons.edit_calendar_rounded),
                    ),
                    child: Text(
                      ExpirationUtils.formatDate(_selectedExpirationDate),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: PantryTheme.darkForest,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: previewStatus.backgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        previewStatus.icon,
                        size: 16,
                        color: previewStatus.foregroundColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Status: ${previewStatus.label} · $previewRelative',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: previewStatus.foregroundColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Today'),
                      onPressed: () => _applyQuickDateOffset(0),
                    ),
                    ActionChip(
                      label: const Text('+3 Days'),
                      onPressed: () => _applyQuickDateOffset(3),
                    ),
                    ActionChip(
                      label: const Text('+7 Days'),
                      onPressed: () => _applyQuickDateOffset(7),
                    ),
                    ActionChip(
                      label: const Text('+14 Days'),
                      onPressed: () => _applyQuickDateOffset(14),
                    ),
                    ActionChip(
                      label: const Text('+30 Days'),
                      onPressed: () => _applyQuickDateOffset(30),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            _FormSectionCard(
              title: 'Additional Notes',
              subtitle: 'Optional shelf, fridge, or batch details',
              icon: Icons.notes_outlined,
              children: [
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    hintText: 'e.g., Top fridge shelf, opened pack...',
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _submitForm,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        widget.isEditing
                            ? Icons.check_rounded
                            : Icons.save_outlined,
                      ),
                label: Text(
                  _isSaving
                      ? 'Saving...'
                      : (widget.isEditing ? 'Save Changes' : 'Add to Pantry'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.children,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: PantryTheme.sageLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: PantryTheme.sagePrimary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: PantryTheme.darkForest,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: PantryTheme.mutedSlate,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}
