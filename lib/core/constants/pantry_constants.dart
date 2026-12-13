class PantryConstants {
  PantryConstants._();

  static const String appName = 'PantryPal';
  static const String appTagline = 'Offline pantry & expiry tracker';
  static const String pantryBoxName = 'pantry_items_encrypted_box';
  static const String encryptionKeyStorageName = 'pantrypal_hive_aes256_key_v1';
  static const int foodItemTypeId = 1;
  static const int expiringSoonThresholdDays = 7;

  static const List<String> defaultUnits = <String>[
    'pieces',
    'kg',
    'g',
    'liters',
    'ml',
    'packs',
    'cans',
    'bunches',
    'bottles',
    'boxes',
  ];
}
