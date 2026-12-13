import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce/hive_ce.dart';

import '../../../../core/constants/pantry_constants.dart';

enum FoodCategory {
  fruitsAndVegetables('Fruits & Vegetables', Icons.eco_outlined),
  dairy('Dairy', Icons.egg_alt_outlined),
  meatAndSeafood('Meat & Seafood', Icons.set_meal_outlined),
  bakery('Bakery', Icons.bakery_dining_outlined),
  grainsAndPasta('Grains & Pasta', Icons.rice_bowl_outlined),
  cannedFood('Canned Food', Icons.inventory_2_outlined),
  snacks('Snacks', Icons.cookie_outlined),
  beverages('Beverages', Icons.local_cafe_outlined),
  other('Other', Icons.kitchen_outlined);

  const FoodCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static FoodCategory fromName(String? rawName) {
    if (rawName == null || rawName.isEmpty) {
      return FoodCategory.other;
    }
    for (final category in FoodCategory.values) {
      if (category.name == rawName || category.label == rawName) {
        return category;
      }
    }
    return FoodCategory.other;
  }
}

class FoodItemModel extends Equatable {
  const FoodItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.expirationDate,
    this.photoPath,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final FoodCategory category;
  final double quantity;
  final String unit;
  final DateTime expirationDate;
  final String? photoPath;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  FoodItemModel copyWith({
    String? id,
    String? name,
    FoodCategory? category,
    double? quantity,
    String? unit,
    DateTime? expirationDate,
    String? photoPath,
    bool clearPhoto = false,
    String? notes,
    bool clearNotes = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FoodItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      expirationDate: expirationDate ?? this.expirationDate,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    category,
    quantity,
    unit,
    expirationDate,
    photoPath,
    notes,
    createdAt,
    updatedAt,
  ];
}

class FoodItemModelAdapter extends TypeAdapter<FoodItemModel> {
  @override
  int get typeId => PantryConstants.foodItemTypeId;

  @override
  FoodItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    final id = (fields[0] as String?) ?? '';
    final name = (fields[1] as String?) ?? '';
    final category = FoodCategory.fromName(fields[2] as String?);
    final rawQty = fields[3];
    final quantity = rawQty is num ? rawQty.toDouble() : 1.0;
    final unit = (fields[4] as String?) ?? 'pieces';
    final expirationDate =
        (fields[5] as DateTime?) ?? DateTime.now().add(const Duration(days: 7));
    final notes = fields[6] as String?;
    final createdAt = (fields[7] as DateTime?) ?? DateTime.now();
    final updatedAt = (fields[8] as DateTime?) ?? createdAt;
    final photoPath = fields[9] as String?;

    return FoodItemModel(
      id: id,
      name: name,
      category: category,
      quantity: quantity,
      unit: unit,
      expirationDate: expirationDate,
      photoPath: (photoPath != null && photoPath.trim().isNotEmpty)
          ? photoPath.trim()
          : null,
      notes: (notes != null && notes.trim().isNotEmpty) ? notes : null,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  void write(BinaryWriter writer, FoodItemModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.category.name)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.unit)
      ..writeByte(5)
      ..write(obj.expirationDate)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt)
      ..writeByte(9)
      ..write(obj.photoPath);
  }
}
