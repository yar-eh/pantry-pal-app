import '../../data/models/food_item_model.dart';

abstract class PantryRepository {
  Future<List<FoodItemModel>> getAllItems();
  Future<void> addItem(FoodItemModel item);
  Future<void> updateItem(FoodItemModel item);
  Future<void> deleteItem(String id);
  Future<String> saveFoodPhoto({
    required String itemId,
    required String sourcePath,
  });
  Future<void> deleteFoodPhoto(String? photoPath);
}
