import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants/pantry_constants.dart';
import '../theme/pantry_theme.dart';

enum ExpirationStatus {
  expired,
  expiringSoon,
  fresh;

  String get label {
    switch (this) {
      case ExpirationStatus.expired:
        return 'Expired';
      case ExpirationStatus.expiringSoon:
        return 'Expiring Soon';
      case ExpirationStatus.fresh:
        return 'Fresh';
    }
  }

  Color get foregroundColor {
    switch (this) {
      case ExpirationStatus.expired:
        return PantryTheme.expiredText;
      case ExpirationStatus.expiringSoon:
        return PantryTheme.soonText;
      case ExpirationStatus.fresh:
        return PantryTheme.freshText;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case ExpirationStatus.expired:
        return PantryTheme.expiredBg;
      case ExpirationStatus.expiringSoon:
        return PantryTheme.soonBg;
      case ExpirationStatus.fresh:
        return PantryTheme.freshBg;
    }
  }

  IconData get icon {
    switch (this) {
      case ExpirationStatus.expired:
        return Icons.event_busy_rounded;
      case ExpirationStatus.expiringSoon:
        return Icons.schedule_rounded;
      case ExpirationStatus.fresh:
        return Icons.eco_rounded;
    }
  }
}

class ExpirationUtils {
  ExpirationUtils._();

  static final DateFormat _dateFormatter = DateFormat('MMM d, y');
  static final DateFormat _dateTimeFormatter = DateFormat('MMM d, y • h:mm a');

  /// Normalizes a [DateTime] to local calendar midnight (00:00:00.000).
  static DateTime normalizeDate(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Calculates expiration status ignoring time-of-day differences.
  /// - Before today -> [ExpirationStatus.expired]
  /// - Within next 7 days including today -> [ExpirationStatus.expiringSoon]
  /// - More than 7 days away -> [ExpirationStatus.fresh]
  static ExpirationStatus calculateStatus(
    DateTime expirationDate, {
    DateTime? referenceDate,
  }) {
    final today = normalizeDate(referenceDate ?? DateTime.now());
    final expDay = normalizeDate(expirationDate);
    final diffDays = expDay.difference(today).inDays;

    if (diffDays < 0) {
      return ExpirationStatus.expired;
    }
    if (diffDays <= PantryConstants.expiringSoonThresholdDays) {
      return ExpirationStatus.expiringSoon;
    }
    return ExpirationStatus.fresh;
  }

  /// Returns a human-readable relative countdown or elapsed description.
  static String relativeExpirationSummary(
    DateTime expirationDate, {
    DateTime? referenceDate,
  }) {
    final today = normalizeDate(referenceDate ?? DateTime.now());
    final expDay = normalizeDate(expirationDate);
    final diffDays = expDay.difference(today).inDays;

    if (diffDays < 0) {
      final overdueDays = diffDays.abs();
      return overdueDays == 1
          ? 'Expired 1 day ago'
          : 'Expired $overdueDays days ago';
    }
    if (diffDays == 0) {
      return 'Expires today';
    }
    if (diffDays == 1) {
      return 'Expires tomorrow';
    }
    return 'Expires in $diffDays days';
  }

  static String formatDate(DateTime date) =>
      _dateFormatter.format(date.toLocal());

  static String formatDateTime(DateTime date) =>
      _dateTimeFormatter.format(date.toLocal());

  static String formatQuantity(double quantity, String unit) {
    final isWhole = quantity == quantity.roundToDouble();
    final formattedQty = isWhole
        ? quantity.toInt().toString()
        : quantity
              .toStringAsFixed(2)
              .replaceFirst(RegExp(r'0+$'), '')
              .replaceFirst(RegExp(r'\.$'), '');
    final trimmedUnit = unit.trim();
    return trimmedUnit.isEmpty ? formattedQty : '$formattedQty $trimmedUnit';
  }
}
