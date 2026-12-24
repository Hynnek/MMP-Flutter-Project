import 'package:bloc/bloc.dart';
import 'package:bungkus_lagi/food/food_event.dart';
import 'package:bungkus_lagi/food/food_state.dart';
import 'package:bungkus_lagi/models/app_notification.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/repositories/food_repository.dart';
import 'package:bungkus_lagi/services/location_service.dart';

class FoodBloc extends Bloc<FoodEvent, FoodState> {
  FoodBloc({required this._repository}) : super(const FoodState()) {
    on<LoadFoods>(_onLoadFoods);
    on<RefreshFoods>(_onRefreshFoods);
    on<GetFoodsByCategory>(_onGetFoodsByCategory);
    on<SearchFoods>(_onSearchFoods);
    on<FilterFreeOnly>(_onFilterFreeOnly);
    on<SortFoods>(_onSortFoods);
    on<AddFood>(_onAddFood);
    on<ClaimFood>(_onClaimFood);
    on<DeleteFood>(_onDeleteFood);
    on<UpdateDistances>(_onUpdateDistances);
    on<MarkNotificationsRead>(_onMarkNotificationsRead);
    on<ClearFoodFeedback>(_onClearFeedback);
  }

  final FoodRepository _repository;

  Future<void> _onLoadFoods(LoadFoods event, Emitter<FoodState> emit) async {
    emit(state.copyWith(status: FoodStatus.loading, clearFeedback: true));
    try {
      final foods = await _repository.getFoods();
      final claims = await _repository.getClaims();
      final notifications = await _repository.getNotifications();
      emit(
        state.copyWith(
          status: FoodStatus.loaded,
          allFoods: foods,
          foods: _applyFilters(
            foods,
            category: state.selectedCategory,
            query: state.searchQuery,
            freeOnly: state.freeOnly,
            sortOption: state.sortOption,
          ),
          claims: claims,
          notifications: notifications,
          clearFeedback: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: FoodStatus.error,
          errorMessage: 'Gagal memuat daftar makanan: $error',
        ),
      );
    }
  }

  Future<void> _onRefreshFoods(
    RefreshFoods event,
    Emitter<FoodState> emit,
  ) async {
    try {
      final foods = await _repository.getFoods(forceRefresh: true);
      final claims = await _repository.getClaims();
      final notifications = await _repository.getNotifications();
      emit(
        state.copyWith(
          status: FoodStatus.loaded,
          allFoods: foods,
          foods: _applyFilters(
            foods,
            category: state.selectedCategory,
            query: state.searchQuery,
            freeOnly: state.freeOnly,
            sortOption: state.sortOption,
          ),
          claims: claims,
          notifications: notifications,
          clearFeedback: true,
        ),
      );
    } catch (error) {
      emit(state.copyWith(errorMessage: 'Gagal menyegarkan data: $error'));
    }
  }

  void _onGetFoodsByCategory(
    GetFoodsByCategory event,
    Emitter<FoodState> emit,
  ) {
    final category = event.category.trim();
    if (category.isEmpty) return;
    emit(
      state.copyWith(
        selectedCategory: category,
        foods: _applyFilters(
          state.allFoods,
          category: category,
          query: state.searchQuery,
          freeOnly: state.freeOnly,
          sortOption: state.sortOption,
        ),
        clearFeedback: true,
      ),
    );
  }

  void _onSearchFoods(SearchFoods event, Emitter<FoodState> emit) {
    emit(
      state.copyWith(
        searchQuery: event.query,
        foods: _applyFilters(
          state.allFoods,
          category: state.selectedCategory,
          query: event.query,
          freeOnly: state.freeOnly,
          sortOption: state.sortOption,
        ),
        clearFeedback: true,
      ),
    );
  }

  void _onFilterFreeOnly(FilterFreeOnly event, Emitter<FoodState> emit) {
    emit(
      state.copyWith(
        freeOnly: event.freeOnly,
        foods: _applyFilters(
          state.allFoods,
          category: state.selectedCategory,
          query: state.searchQuery,
          freeOnly: event.freeOnly,
          sortOption: state.sortOption,
        ),
        clearFeedback: true,
      ),
    );
  }

  void _onSortFoods(SortFoods event, Emitter<FoodState> emit) {
    emit(
      state.copyWith(
        sortOption: event.sortOption,
        foods: _applyFilters(
          state.allFoods,
          category: state.selectedCategory,
          query: state.searchQuery,
          freeOnly: state.freeOnly,
          sortOption: event.sortOption,
        ),
        clearFeedback: true,
      ),
    );
  }

  Future<void> _onAddFood(AddFood event, Emitter<FoodState> emit) async {
    try {
      final saved = await _repository.addFood(event.food);
      final updatedAll = [saved, ...state.allFoods];
      final updatedNotifs = [
        AppNotification(
          id: 'notif-local-${DateTime.now().microsecondsSinceEpoch}',
          title: 'Berhasil membagikan makanan!',
          body:
              '${saved.title} (${saved.remainingPortion} porsi) kini tampil di sekitar kamu.',
          createdAt: DateTime.now(),
          isRead: false,
        ),
        ...state.notifications,
      ];
      emit(
        state.copyWith(
          status: FoodStatus.loaded,
          allFoods: updatedAll,
          foods: _applyFilters(
            updatedAll,
            category: state.selectedCategory,
            query: state.searchQuery,
            freeOnly: state.freeOnly,
            sortOption: state.sortOption,
          ),
          notifications: updatedNotifs,
          infoMessage: '${saved.title} berhasil dibagikan!',
        ),
      );
    } catch (error) {
      emit(state.copyWith(errorMessage: 'Gagal menambahkan makanan: $error'));
    }
  }

  Future<void> _onClaimFood(ClaimFood event, Emitter<FoodState> emit) async {
    final index = state.allFoods.indexWhere((f) => f.id == event.foodId);
    if (index == -1) return;

    final target = state.allFoods[index];
    if (target.remainingPortion <= 0 || event.portions <= 0) {
      emit(state.copyWith(errorMessage: 'Porsi makanan sudah habis.'));
      return;
    }

    try {
      final safePortions = event.portions.clamp(1, target.remainingPortion);
      final claim = await _repository.claimFood(
        food: target,
        portions: safePortions,
      );
      final updatedFood = target.copyWith(
        remainingPortion:
            (target.remainingPortion - safePortions).clamp(0, 999),
      );
      final updatedAll = List<Food>.from(state.allFoods);
      updatedAll[index] = updatedFood;

      final updatedNotifs = [
        AppNotification(
          id: 'notif-claim-${DateTime.now().microsecondsSinceEpoch}',
          title: 'Klaim berhasil: ${target.title}',
          body:
              'Ambil $safePortions porsi di ${target.sellerName} sebelum pukul ${target.pickupDeadline}.',
          createdAt: DateTime.now(),
          isRead: false,
        ),
        ...state.notifications,
      ];

      emit(
        state.copyWith(
          allFoods: updatedAll,
          foods: _applyFilters(
            updatedAll,
            category: state.selectedCategory,
            query: state.searchQuery,
            freeOnly: state.freeOnly,
            sortOption: state.sortOption,
          ),
          claims: [claim, ...state.claims],
          notifications: updatedNotifs,
          infoMessage:
              'Berhasil mengklaim $safePortions porsi ${target.title}!',
        ),
      );
    } catch (error) {
      emit(state.copyWith(errorMessage: 'Gagal mengklaim makanan: $error'));
    }
  }

  Future<void> _onDeleteFood(DeleteFood event, Emitter<FoodState> emit) async {
    try {
      await _repository.deleteFood(event.foodId);
      final updatedAll =
          state.allFoods.where((food) => food.id != event.foodId).toList();
      emit(
        state.copyWith(
          allFoods: updatedAll,
          foods: _applyFilters(
            updatedAll,
            category: state.selectedCategory,
            query: state.searchQuery,
            freeOnly: state.freeOnly,
            sortOption: state.sortOption,
          ),
          infoMessage: 'Listing makanan berhasil dihapus.',
        ),
      );
    } catch (error) {
      emit(state.copyWith(errorMessage: 'Gagal menghapus makanan: $error'));
    }
  }

  void _onUpdateDistances(UpdateDistances event, Emitter<FoodState> emit) {
    final recalculated = state.allFoods.map((food) {
      final km = LocationService.calculateDistanceKm(
        startLatitude: event.latitude,
        startLongitude: event.longitude,
        endLatitude: food.latitude,
        endLongitude: food.longitude,
      );
      return food.copyWith(distanceKm: km);
    }).toList();

    emit(
      state.copyWith(
        allFoods: recalculated,
        foods: _applyFilters(
          recalculated,
          category: state.selectedCategory,
          query: state.searchQuery,
          freeOnly: state.freeOnly,
          sortOption: state.sortOption,
        ),
      ),
    );
  }

  Future<void> _onMarkNotificationsRead(
    MarkNotificationsRead event,
    Emitter<FoodState> emit,
  ) async {
    await _repository.markAllNotificationsRead();
    final updated =
        state.notifications.map((n) => n.copyWith(isRead: true)).toList();
    emit(state.copyWith(notifications: updated));
  }

  void _onClearFeedback(ClearFoodFeedback event, Emitter<FoodState> emit) {
    emit(state.copyWith(clearFeedback: true));
  }

  List<Food> _applyFilters(
    List<Food> source, {
    required String category,
    required String query,
    required bool freeOnly,
    required FoodSortOption sortOption,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final filtered = source.where((food) {
      final matchCategory = category == 'Semua' || food.category == category;
      final matchFree = !freeOnly || food.isFree || food.price <= 0;
      final matchQuery = normalizedQuery.isEmpty ||
          food.title.toLowerCase().contains(normalizedQuery) ||
          food.sellerName.toLowerCase().contains(normalizedQuery) ||
          food.category.toLowerCase().contains(normalizedQuery) ||
          food.pickupAddress.toLowerCase().contains(normalizedQuery);
      return matchCategory && matchFree && matchQuery;
    }).toList();

    switch (sortOption) {
      case FoodSortOption.nearest:
        filtered.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case FoodSortOption.mostPortions:
        filtered.sort(
          (a, b) => b.remainingPortion.compareTo(a.remainingPortion),
        );
      case FoodSortOption.lowestPrice:
        filtered.sort((a, b) {
          final priceA = a.isFree ? 0.0 : a.price;
          final priceB = b.isFree ? 0.0 : b.price;
          return priceA.compareTo(priceB);
        });
    }
    return filtered;
  }
}
