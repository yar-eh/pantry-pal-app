import 'package:equatable/equatable.dart';

import '../../../../core/utils/expiration_utils.dart';
import '../../data/models/food_item_model.dart';

sealed class PantryState extends Equatable {
  const PantryState({
    this.searchQuery = '',
    this.selectedCategory,
    this.selectedStatus,
    this.totalCount = 0,
    this.expiringSoonCount = 0,
    this.expiredCount = 0,
    this.freshCount = 0,
  });

  final String searchQuery;
  final FoodCategory? selectedCategory;
  final ExpirationStatus? selectedStatus;
  final int totalCount;
  final int expiringSoonCount;
  final int expiredCount;
  final int freshCount;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedCategory != null ||
      selectedStatus != null;

  @override
  List<Object?> get props => <Object?>[
    searchQuery,
    selectedCategory,
    selectedStatus,
    totalCount,
    expiringSoonCount,
    expiredCount,
    freshCount,
  ];
}

final class PantryInitial extends PantryState {
  const PantryInitial();
}

final class PantryLoading extends PantryState {
  const PantryLoading({
    super.searchQuery,
    super.selectedCategory,
    super.selectedStatus,
    super.totalCount,
    super.expiringSoonCount,
    super.expiredCount,
    super.freshCount,
  });
}

final class PantryLoaded extends PantryState {
  const PantryLoaded({
    required this.items,
    required this.allItems,
    super.searchQuery,
    super.selectedCategory,
    super.selectedStatus,
    required super.totalCount,
    required super.expiringSoonCount,
    required super.expiredCount,
    required super.freshCount,
    this.feedbackMessage,
    this.isErrorFeedback = false,
  });

  final List<FoodItemModel> items;
  final List<FoodItemModel> allItems;
  final String? feedbackMessage;
  final bool isErrorFeedback;

  @override
  List<Object?> get props => <Object?>[
    ...super.props,
    items,
    allItems,
    feedbackMessage,
    isErrorFeedback,
  ];
}

final class PantryEmpty extends PantryState {
  const PantryEmpty({
    super.searchQuery,
    super.selectedCategory,
    super.selectedStatus,
    super.totalCount = 0,
    super.expiringSoonCount = 0,
    super.expiredCount = 0,
    super.freshCount = 0,
    this.isFilteredEmpty = false,
    this.feedbackMessage,
  });

  final bool isFilteredEmpty;
  final String? feedbackMessage;

  @override
  List<Object?> get props => <Object?>[
    ...super.props,
    isFilteredEmpty,
    feedbackMessage,
  ];
}

final class PantryError extends PantryState {
  const PantryError({
    required this.message,
    super.searchQuery,
    super.selectedCategory,
    super.selectedStatus,
    super.totalCount,
    super.expiringSoonCount,
    super.expiredCount,
    super.freshCount,
  });

  final String message;

  @override
  List<Object?> get props => <Object?>[...super.props, message];
}
