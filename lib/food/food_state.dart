import 'package:bungkus_lagi/food/food_event.dart';
import 'package:bungkus_lagi/models/app_notification.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/models/food_claim.dart';
import 'package:equatable/equatable.dart';

enum FoodStatus { initial, loading, loaded, error }

class FoodState extends Equatable {
  static const int baseCommunityPortions = 1284;
  static const int baseWastePreventedKg = 642;

  final FoodStatus status;
  final List<Food> allFoods;
  final List<Food> foods;
  final List<FoodClaim> claims;
  final List<AppNotification> notifications;
  final String selectedCategory;
  final String searchQuery;
  final bool freeOnly;
  final FoodSortOption sortOption;
  final String? errorMessage;
  final String? infoMessage;

  const FoodState({
    this.status = FoodStatus.initial,
    this.allFoods = const [],
    this.foods = const [],
    this.claims = const [],
    this.notifications = const [],
    this.selectedCategory = 'Semua',
    this.searchQuery = '',
    this.freeOnly = false,
    this.sortOption = FoodSortOption.nearest,
    this.errorMessage,
    this.infoMessage,
  });

  int get userSavedPortions =>
      claims.fold(0, (sum, claim) => sum + claim.portions);

  int get totalSavedPortions => baseCommunityPortions + userSavedPortions;

  int get totalWastePreventedKg =>
      baseWastePreventedKg + (userSavedPortions * 0.5).round();

  int get unreadNotificationCount =>
      notifications.where((item) => !item.isRead).length;

  FoodState copyWith({
    FoodStatus? status,
    List<Food>? allFoods,
    List<Food>? foods,
    List<FoodClaim>? claims,
    List<AppNotification>? notifications,
    String? selectedCategory,
    String? searchQuery,
    bool? freeOnly,
    FoodSortOption? sortOption,
    String? errorMessage,
    String? infoMessage,
    bool clearFeedback = false,
  }) {
    return FoodState(
      status: status ?? this.status,
      allFoods: allFoods ?? this.allFoods,
      foods: foods ?? this.foods,
      claims: claims ?? this.claims,
      notifications: notifications ?? this.notifications,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      freeOnly: freeOnly ?? this.freeOnly,
      sortOption: sortOption ?? this.sortOption,
      errorMessage: clearFeedback ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearFeedback ? null : (infoMessage ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    allFoods,
    foods,
    claims,
    notifications,
    selectedCategory,
    searchQuery,
    freeOnly,
    sortOption,
    errorMessage,
    infoMessage,
  ];
}
