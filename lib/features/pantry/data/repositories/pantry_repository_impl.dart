import '../../domain/repositories/pantry_repository.dart';
import '../datasources/pantry_local_datasource.dart';
import '../models/food_item_model.dart';

class PantryRepositoryImpl implements PantryRepository {
  PantryRepositoryImpl({required PantryLocalDataSource localDataSource})
    : _localDataSource = localDataSource;

  final PantryLocalDataSource _localDataSource;

  @override
  Future<List<FoodItemModel>> getAllItems() {
    return _localDataSource.getAllItems();
  }

  @override
  Future<void> addItem(FoodItemModel item) {
    return _localDataSource.saveItem(item);
  }

  @override
  Future<void> updateItem(FoodItemModel item) {
    return _localDataSource.saveItem(item);
  }

  @override
  Future<void> deleteItem(String id) {
    return _localDataSource.deleteItem(id);
  }

  @override
  Future<String> saveFoodPhoto({
    required String itemId,
    required String sourcePath,
  }) {
    return _localDataSource.persistFoodPhoto(
      itemId: itemId,
      sourcePath: sourcePath,
    );
  }

  @override
  Future<void> deleteFoodPhoto(String? photoPath) {
    return _localDataSource.deleteFoodPhoto(photoPath);
  }
}
