import 'package:bungkus_lagi/models/food.dart';
import 'package:equatable/equatable.dart';

enum FoodSortOption { nearest, mostPortions, lowestPrice }

abstract class FoodEvent extends Equatable {
  const FoodEvent();

  @override
  List<Object?> get props => [];
}

final class LoadFoods extends FoodEvent {
  const LoadFoods();
}

final class RefreshFoods extends FoodEvent {
  const RefreshFoods();
}

final class GetFoodsByCategory extends FoodEvent {
  final String category;

  const GetFoodsByCategory({required this.category});

  @override
  List<Object?> get props => [category];
}

final class SearchFoods extends FoodEvent {
  final String query;

  const SearchFoods({required this.query});

  @override
  List<Object?> get props => [query];
}

final class FilterFreeOnly extends FoodEvent {
  final bool freeOnly;

  const FilterFreeOnly({required this.freeOnly});

  @override
  List<Object?> get props => [freeOnly];
}

final class SortFoods extends FoodEvent {
  final FoodSortOption sortOption;

  const SortFoods({required this.sortOption});

  @override
  List<Object?> get props => [sortOption];
}

final class AddFood extends FoodEvent {
  final Food food;

  const AddFood({required this.food});

  @override
  List<Object?> get props => [food];
}

final class ClaimFood extends FoodEvent {
  final String foodId;
  final int portions;

  const ClaimFood({required this.foodId, required this.portions});

  @override
  List<Object?> get props => [foodId, portions];
}

final class DeleteFood extends FoodEvent {
  final String foodId;

  const DeleteFood({required this.foodId});

  @override
  List<Object?> get props => [foodId];
}

final class UpdateDistances extends FoodEvent {
  final double latitude;
  final double longitude;

  const UpdateDistances({required this.latitude, required this.longitude});

  @override
  List<Object?> get props => [latitude, longitude];
}

final class MarkNotificationsRead extends FoodEvent {
  const MarkNotificationsRead();
}

final class ClearFoodFeedback extends FoodEvent {
  const ClearFoodFeedback();
}
