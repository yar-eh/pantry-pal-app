import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/expiration_utils.dart';
import '../../data/datasources/pantry_local_datasource.dart';
import '../../data/models/food_item_model.dart';
import '../../domain/repositories/pantry_repository.dart';
import 'pantry_state.dart';

class PantryCubit extends Cubit<PantryState> {
  PantryCubit({required PantryRepository repository, Uuid uuid = const Uuid()})
    : _repository = repository,
      _uuid = uuid,
      super(const PantryInitial());

  final PantryRepository _repository;
  final Uuid _uuid;

  List<FoodItemModel> _allItems = const <FoodItemModel>[];
  String _searchQuery = '';
  FoodCategory? _selectedCategory;
  ExpirationStatus? _selectedStatus;

  Future<void> loadItems({String? feedbackMessage}) async {
    emit(
      PantryLoading(
        searchQuery: _searchQuery,
        selectedCategory: _selectedCategory,
        selectedStatus: _selectedStatus,
        totalCount: _allItems.length,
        expiringSoonCount: _countByStatus(ExpirationStatus.expiringSoon),
        expiredCount: _countByStatus(ExpirationStatus.expired),
        freshCount: _countByStatus(ExpirationStatus.fresh),
      ),
    );

    try {
      final items = await _repository.getAllItems();
      _allItems = List<FoodItemModel>.unmodifiable(items);
      _emitFilteredState(feedbackMessage: feedbackMessage);
    } on PantryStorageException catch (e) {
      emit(
        PantryError(
          message: e.message,
          searchQuery: _searchQuery,
          selectedCategory: _selectedCategory,
          selectedStatus: _selectedStatus,
          totalCount: _allItems.length,
          expiringSoonCount: _countByStatus(ExpirationStatus.expiringSoon),
          expiredCount: _countByStatus(ExpirationStatus.expired),
          freshCount: _countByStatus(ExpirationStatus.fresh),
        ),
      );
    } catch (_) {
      emit(
        PantryError(
          message: 'An unexpected error occurred while loading pantry items.',
          searchQuery: _searchQuery,
          selectedCategory: _selectedCategory,
          selectedStatus: _selectedStatus,
        ),
      );
    }
  }

  Future<bool> addItem({
    required String name,
    required FoodCategory category,
    required double quantity,
    required String unit,
    required DateTime expirationDate,
    String? photoPath,
    String? notes,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty || quantity <= 0 || !quantity.isFinite) {
      _emitErrorWithCurrentCriteria(
        'Please enter a valid item name and quantity greater than zero.',
      );
      return false;
    }

    final itemId = _uuid.v4();
    String? persistedPhotoPath;

    try {
      if (photoPath != null && photoPath.trim().isNotEmpty) {
        persistedPhotoPath = await _repository.saveFoodPhoto(
          itemId: itemId,
          sourcePath: photoPath.trim(),
        );
      }

      final now = DateTime.now();
      final cleanedNotes = (notes != null && notes.trim().isNotEmpty)
          ? notes.trim()
          : null;

      final newItem = FoodItemModel(
        id: itemId,
        name: trimmedName,
        category: category,
        quantity: quantity,
        unit: unit.trim().isEmpty ? 'pieces' : unit.trim(),
        expirationDate: ExpirationUtils.normalizeDate(expirationDate),
        photoPath: persistedPhotoPath,
        notes: cleanedNotes,
        createdAt: now,
        updatedAt: now,
      );

      await _repository.addItem(newItem);
      final updatedList = <FoodItemModel>[..._allItems, newItem]
        ..sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
      _allItems = List<FoodItemModel>.unmodifiable(updatedList);
      _emitFilteredState(feedbackMessage: 'Added "${newItem.name}" to pantry.');
      return true;
    } on PantryStorageException catch (e) {
      await _repository.deleteFoodPhoto(persistedPhotoPath);
      _emitErrorWithCurrentCriteria(e.message);
      return false;
    } catch (_) {
      await _repository.deleteFoodPhoto(persistedPhotoPath);
      _emitErrorWithCurrentCriteria('Failed to add food item.');
      return false;
    }
  }

  Future<bool> updateItem({
    required FoodItemModel existingItem,
    required String name,
    required FoodCategory category,
    required double quantity,
    required String unit,
    required DateTime expirationDate,
    String? photoPath,
    bool removePhoto = false,
    String? notes,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty || quantity <= 0 || !quantity.isFinite) {
      _emitErrorWithCurrentCriteria(
        'Please enter a valid item name and quantity greater than zero.',
      );
      return false;
    }

    final previousPhotoPath = existingItem.photoPath;
    String? nextPhotoPath = previousPhotoPath;
    String? newlySavedPhotoPath;

    try {
      if (removePhoto) {
        nextPhotoPath = null;
      } else if (photoPath != null &&
          photoPath.trim().isNotEmpty &&
          photoPath.trim() != previousPhotoPath) {
        newlySavedPhotoPath = await _repository.saveFoodPhoto(
          itemId: existingItem.id,
          sourcePath: photoPath.trim(),
        );
        nextPhotoPath = newlySavedPhotoPath;
      }

      final cleanedNotes = (notes != null && notes.trim().isNotEmpty)
          ? notes.trim()
          : null;

      final updatedItem = existingItem.copyWith(
        name: trimmedName,
        category: category,
        quantity: quantity,
        unit: unit.trim().isEmpty ? 'pieces' : unit.trim(),
        expirationDate: ExpirationUtils.normalizeDate(expirationDate),
        photoPath: nextPhotoPath,
        clearPhoto: nextPhotoPath == null,
        notes: cleanedNotes,
        clearNotes: cleanedNotes == null,
        updatedAt: DateTime.now(),
      );

      await _repository.updateItem(updatedItem);

      if (previousPhotoPath != null && previousPhotoPath != nextPhotoPath) {
        await _repository.deleteFoodPhoto(previousPhotoPath);
      }

      final updatedList =
          _allItems
              .map((item) => item.id == updatedItem.id ? updatedItem : item)
              .toList()
            ..sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
      _allItems = List<FoodItemModel>.unmodifiable(updatedList);
      _emitFilteredState(feedbackMessage: 'Updated "${updatedItem.name}".');
      return true;
    } on PantryStorageException catch (e) {
      await _repository.deleteFoodPhoto(newlySavedPhotoPath);
      _emitErrorWithCurrentCriteria(e.message);
      return false;
    } catch (_) {
      await _repository.deleteFoodPhoto(newlySavedPhotoPath);
      _emitErrorWithCurrentCriteria('Failed to update food item.');
      return false;
    }
  }

  Future<bool> deleteItem(FoodItemModel item) async {
    try {
      await _repository.deleteItem(item.id);
      final updatedList = _allItems
          .where((existing) => existing.id != item.id)
          .toList();
      _allItems = List<FoodItemModel>.unmodifiable(updatedList);
      _emitFilteredState(
        feedbackMessage: 'Removed "${item.name}" from pantry.',
      );
      return true;
    } on PantryStorageException catch (e) {
      _emitErrorWithCurrentCriteria(e.message);
      return false;
    } catch (_) {
      _emitErrorWithCurrentCriteria('Failed to delete food item.');
      return false;
    }
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    _emitFilteredState();
  }

  void selectCategory(FoodCategory? category) {
    _selectedCategory = category;
    _emitFilteredState();
  }

  void toggleStatusFilter(ExpirationStatus? status) {
    if (status == null || _selectedStatus == status) {
      _selectedStatus = null;
    } else {
      _selectedStatus = status;
    }
    _emitFilteredState();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedStatus = null;
    _emitFilteredState();
  }

  void consumeFeedback() {
    if (state is PantryLoaded) {
      final current = state as PantryLoaded;
      if (current.feedbackMessage != null) {
        emit(
          PantryLoaded(
            items: current.items,
            allItems: current.allItems,
            searchQuery: current.searchQuery,
            selectedCategory: current.selectedCategory,
            selectedStatus: current.selectedStatus,
            totalCount: current.totalCount,
            expiringSoonCount: current.expiringSoonCount,
            expiredCount: current.expiredCount,
            freshCount: current.freshCount,
          ),
        );
      }
    }
  }

  int _countByStatus(ExpirationStatus status) {
    return _allItems
        .where(
          (item) =>
              ExpirationUtils.calculateStatus(item.expirationDate) == status,
        )
        .length;
  }

  List<FoodItemModel> _applyFilters() {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    return _allItems
        .where((item) {
          final matchesQuery =
              normalizedQuery.isEmpty ||
              item.name.toLowerCase().contains(normalizedQuery);
          final matchesCategory =
              _selectedCategory == null || item.category == _selectedCategory;
          final itemStatus = ExpirationUtils.calculateStatus(
            item.expirationDate,
          );
          final matchesStatus =
              _selectedStatus == null || itemStatus == _selectedStatus;
          return matchesQuery && matchesCategory && matchesStatus;
        })
        .toList(growable: false);
  }

  void _emitFilteredState({String? feedbackMessage}) {
    final total = _allItems.length;
    final soon = _countByStatus(ExpirationStatus.expiringSoon);
    final expired = _countByStatus(ExpirationStatus.expired);
    final fresh = _countByStatus(ExpirationStatus.fresh);

    if (_allItems.isEmpty) {
      emit(
        PantryEmpty(
          searchQuery: _searchQuery,
          selectedCategory: _selectedCategory,
          selectedStatus: _selectedStatus,
          totalCount: 0,
          expiringSoonCount: 0,
          expiredCount: 0,
          freshCount: 0,
          isFilteredEmpty: false,
          feedbackMessage: feedbackMessage,
        ),
      );
      return;
    }

    final filtered = _applyFilters();
    if (filtered.isEmpty) {
      emit(
        PantryEmpty(
          searchQuery: _searchQuery,
          selectedCategory: _selectedCategory,
          selectedStatus: _selectedStatus,
          totalCount: total,
          expiringSoonCount: soon,
          expiredCount: expired,
          freshCount: fresh,
          isFilteredEmpty: true,
          feedbackMessage: feedbackMessage,
        ),
      );
      return;
    }

    emit(
      PantryLoaded(
        items: filtered,
        allItems: _allItems,
        searchQuery: _searchQuery,
        selectedCategory: _selectedCategory,
        selectedStatus: _selectedStatus,
        totalCount: total,
        expiringSoonCount: soon,
        expiredCount: expired,
        freshCount: fresh,
        feedbackMessage: feedbackMessage,
      ),
    );
  }

  void _emitErrorWithCurrentCriteria(String message) {
    emit(
      PantryError(
        message: message,
        searchQuery: _searchQuery,
        selectedCategory: _selectedCategory,
        selectedStatus: _selectedStatus,
        totalCount: _allItems.length,
        expiringSoonCount: _countByStatus(ExpirationStatus.expiringSoon),
        expiredCount: _countByStatus(ExpirationStatus.expired),
        freshCount: _countByStatus(ExpirationStatus.fresh),
      ),
    );
  }
}
