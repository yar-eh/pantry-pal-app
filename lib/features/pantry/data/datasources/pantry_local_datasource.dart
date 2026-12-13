import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/constants/pantry_constants.dart';
import '../models/food_item_model.dart';

class PantryStorageException implements Exception {
  const PantryStorageException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'PantryStorageException: $message';
}

abstract class PantryLocalDataSource {
  Future<List<FoodItemModel>> getAllItems();
  Future<void> saveItem(FoodItemModel item);
  Future<void> deleteItem(String id);
  Future<void> clearAllItems();
  Future<String> persistFoodPhoto({
    required String itemId,
    required String sourcePath,
  });
  Future<void> deleteFoodPhoto(String? photoPath);
}

class PantryLocalDataSourceImpl implements PantryLocalDataSource {
  PantryLocalDataSourceImpl({
    required HiveInterface hive,
    required FlutterSecureStorage secureStorage,
    Directory? storageDirectory,
  }) : _hive = hive,
       _secureStorage = secureStorage,
       _storageDirectory = storageDirectory;

  final HiveInterface _hive;
  final FlutterSecureStorage _secureStorage;
  final Directory? _storageDirectory;

  Completer<Box<FoodItemModel>>? _openBoxCompleter;
  bool _isHiveInitialized = false;

  Future<Directory> _resolveBaseDirectory() async {
    if (_storageDirectory != null) {
      if (!await _storageDirectory.exists()) {
        await _storageDirectory.create(recursive: true);
      }
      return _storageDirectory;
    }
    return getApplicationDocumentsDirectory();
  }

  Future<Directory> _resolvePhotosDirectory() async {
    final baseDir = await _resolveBaseDirectory();
    final photosDir = Directory('${baseDir.path}/pantry_photos');
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    return photosDir;
  }

  Future<Box<FoodItemModel>> _ensureBoxOpen() async {
    if (_openBoxCompleter != null) {
      return _openBoxCompleter!.future;
    }

    final existingBox = _hive.isBoxOpen(PantryConstants.pantryBoxName)
        ? _hive.box<FoodItemModel>(PantryConstants.pantryBoxName)
        : null;
    if (existingBox != null && existingBox.isOpen) {
      return existingBox;
    }

    final completer = Completer<Box<FoodItemModel>>();
    _openBoxCompleter = completer;

    try {
      if (!_isHiveInitialized) {
        final dir = await _resolveBaseDirectory();
        _hive.init(dir.path);
        _isHiveInitialized = true;
      }

      final adapter = FoodItemModelAdapter();
      if (!_hive.isAdapterRegistered(adapter.typeId)) {
        _hive.registerAdapter<FoodItemModel>(adapter);
      }

      final encryptionKey = await _getOrCreateEncryptionKey();
      final cipher = HiveAesCipher(encryptionKey);

      Box<FoodItemModel> box;
      try {
        box = await _hive.openBox<FoodItemModel>(
          PantryConstants.pantryBoxName,
          encryptionCipher: cipher,
        );
      } catch (openError) {
        try {
          await _hive.deleteBoxFromDisk(PantryConstants.pantryBoxName);
          box = await _hive.openBox<FoodItemModel>(
            PantryConstants.pantryBoxName,
            encryptionCipher: cipher,
          );
        } catch (recoveryError) {
          throw PantryStorageException(
            'Unable to open encrypted pantry database.',
            cause: recoveryError,
          );
        }
      }

      completer.complete(box);
      return box;
    } catch (e) {
      if (!completer.isCompleted) {
        completer.completeError(e);
      }
      rethrow;
    } finally {
      _openBoxCompleter = null;
    }
  }

  Future<Uint8List> _getOrCreateEncryptionKey() async {
    try {
      final storedBase64 = await _secureStorage.read(
        key: PantryConstants.encryptionKeyStorageName,
      );

      if (storedBase64 != null && storedBase64.isNotEmpty) {
        final decoded = base64Url.decode(storedBase64);
        if (decoded.length == 32) {
          return Uint8List.fromList(decoded);
        }
        throw const PantryStorageException(
          'Stored encryption key has an invalid length.',
        );
      }

      final newKey = _hive.generateSecureKey();
      if (newKey.length != 32) {
        throw const PantryStorageException(
          'Generated encryption key is not 256 bits.',
        );
      }

      await _secureStorage.write(
        key: PantryConstants.encryptionKeyStorageName,
        value: base64UrlEncode(newKey),
      );

      return Uint8List.fromList(newKey);
    } on PantryStorageException {
      rethrow;
    } catch (e) {
      throw PantryStorageException(
        'Failed to access or generate secure encryption key.',
        cause: e,
      );
    }
  }

  @override
  Future<String> persistFoodPhoto({
    required String itemId,
    required String sourcePath,
  }) async {
    try {
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) {
        throw const PantryStorageException(
          'Selected photo file does not exist.',
        );
      }

      final photosDir = await _resolvePhotosDirectory();
      final dotIndex = sourcePath.lastIndexOf('.');
      final rawExt = dotIndex != -1
          ? sourcePath.substring(dotIndex).toLowerCase()
          : '';
      final ext =
          (rawExt.length <= 5 && RegExp(r'^\.[a-z0-9]+$').hasMatch(rawExt))
          ? rawExt
          : '.jpg';

      final stamp = DateTime.now().microsecondsSinceEpoch;
      final destPath = '${photosDir.path}/${itemId}_$stamp$ext';
      final copied = await sourceFile.copy(destPath);
      return copied.path;
    } on PantryStorageException {
      rethrow;
    } catch (e) {
      throw PantryStorageException(
        'Failed to save food photo locally.',
        cause: e,
      );
    }
  }

  @override
  Future<void> deleteFoodPhoto(String? photoPath) async {
    if (photoPath == null || photoPath.trim().isEmpty) return;
    try {
      final file = File(photoPath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore missing or locked image file cleanup errors.
    }
  }

  @override
  Future<List<FoodItemModel>> getAllItems() async {
    try {
      final box = await _ensureBoxOpen();
      final items = box.values.toList();
      items.sort((a, b) => a.expirationDate.compareTo(b.expirationDate));
      return items;
    } on PantryStorageException {
      rethrow;
    } catch (e) {
      throw PantryStorageException(
        'Failed to load pantry items from storage.',
        cause: e,
      );
    }
  }

  @override
  Future<void> saveItem(FoodItemModel item) async {
    try {
      final box = await _ensureBoxOpen();
      await box.put(item.id, item);
      await box.flush();
    } on PantryStorageException {
      rethrow;
    } catch (e) {
      throw PantryStorageException('Failed to save pantry item.', cause: e);
    }
  }

  @override
  Future<void> deleteItem(String id) async {
    try {
      final box = await _ensureBoxOpen();
      final existing = box.get(id);
      await box.delete(id);
      await box.flush();
      if (existing?.photoPath != null) {
        await deleteFoodPhoto(existing!.photoPath);
      }
    } on PantryStorageException {
      rethrow;
    } catch (e) {
      throw PantryStorageException('Failed to delete pantry item.', cause: e);
    }
  }

  @override
  Future<void> clearAllItems() async {
    try {
      final box = await _ensureBoxOpen();
      final all = box.values.toList();
      await box.clear();
      await box.flush();
      for (final item in all) {
        await deleteFoodPhoto(item.photoPath);
      }
    } on PantryStorageException {
      rethrow;
    } catch (e) {
      throw PantryStorageException('Failed to clear pantry items.', cause: e);
    }
  }
}
