import 'package:bungkus_lagi/data/seed_foods.dart';
import 'package:bungkus_lagi/firestore_service.dart';
import 'package:bungkus_lagi/models/app_notification.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/models/food_claim.dart';
import 'package:bungkus_lagi/services/food_db.dart';

abstract class FoodRepository {
  Future<List<Food>> getFoods({bool forceRefresh = false});
  Future<Food> addFood(Food food);
  Future<FoodClaim> claimFood({required Food food, required int portions});
  Future<void> deleteFood(String foodId);
  Future<List<FoodClaim>> getClaims();
  Future<List<AppNotification>> getNotifications();
  Future<void> markAllNotificationsRead();
  bool get isRemoteConnected;
}

class AppFoodRepository implements FoodRepository {
  AppFoodRepository({
    required FirestoreService firestoreService,
    required this._foodDb,
  }) : _firestore = firestoreService;

  final FirestoreService _firestore;
  final FoodDb _foodDb;

  @override
  bool get isRemoteConnected => _firestore.isAvailable;

  @override
  Future<List<Food>> getFoods({bool forceRefresh = false}) async {
    if (_firestore.isAvailable) {
      try {
        final remoteFoods = await _firestore.getFoods();
        if (remoteFoods.isNotEmpty) {
          await _safeCacheFoods(remoteFoods);
          return remoteFoods;
        }
        final seeds = buildSeedFoods();
        for (final food in seeds) {
          await _firestore.addFood(food);
        }
        await _safeCacheFoods(seeds);
        return seeds;
      } catch (_) {
      }
    }

    try {
      final cachedFoods = await _foodDb.getFoods();
      if (cachedFoods.isNotEmpty) {
        return cachedFoods;
      }
      final seeds = buildSeedFoods();
      await _foodDb.saveFoods(seeds);
      return seeds;
    } catch (_) {
      return buildSeedFoods();
    }
  }

  @override
  Future<Food> addFood(Food food) async {
    final normalized = food.id.isEmpty
        ? food.copyWith(
            id: 'food-${DateTime.now().microsecondsSinceEpoch}',
            createdAt: food.createdAt ?? DateTime.now(),
          )
        : food;

    if (_firestore.isAvailable) {
      try {
        await _firestore.addFood(normalized);
      } catch (_) {
      }
    }

    try {
      await _foodDb.insertFood(normalized);
      await _foodDb.insertNotification(
        AppNotification(
          id: 'notif-${DateTime.now().microsecondsSinceEpoch}',
          title: 'Berhasil membagikan makanan!',
          body:
              '${normalized.title} (${normalized.remainingPortion} porsi) kini tampil untuk komunitas sekitar.',
          createdAt: DateTime.now(),
          isRead: false,
        ),
      );
    } catch (_) {}

    return normalized;
  }

  @override
  Future<FoodClaim> claimFood({
    required Food food,
    required int portions,
  }) async {
    final safePortions = portions.clamp(1, food.remainingPortion);
    final updatedPortion = (food.remainingPortion - safePortions).clamp(0, 999);
    final claim = FoodClaim(
      id: 'claim-${DateTime.now().microsecondsSinceEpoch}',
      foodId: food.id,
      foodTitle: food.title,
      sellerName: food.sellerName,
      portions: safePortions,
      pickupDeadline: food.pickupDeadline,
      claimedAt: DateTime.now(),
      status: 'Menunggu Diambil',
    );
    final notification = AppNotification(
      id: 'notif-${DateTime.now().microsecondsSinceEpoch}',
      title: 'Klaim berhasil: ${food.title}',
      body:
          'Ambil $safePortions porsi di ${food.sellerName} sebelum pukul ${food.pickupDeadline}.',
      createdAt: DateTime.now(),
      isRead: false,
    );

    if (_firestore.isAvailable) {
      try {
        await _firestore.updateFoodPortion(food.id, updatedPortion);
        await _firestore.addClaim(claim);
        await _firestore.addNotification(notification);
      } catch (_) {}
    }

    try {
      await _foodDb.updateFoodPortion(food.id, updatedPortion);
      await _foodDb.insertClaim(claim);
      await _foodDb.insertNotification(notification);
    } catch (_) {}

    return claim;
  }

  @override
  Future<void> deleteFood(String foodId) async {
    if (_firestore.isAvailable) {
      try {
        await _firestore.deleteFood(foodId);
      } catch (_) {}
    }
    try {
      await _foodDb.deleteFood(foodId);
    } catch (_) {}
  }

  @override
  Future<List<FoodClaim>> getClaims() async {
    if (_firestore.isAvailable) {
      try {
        final remoteClaims = await _firestore.getClaims();
        if (remoteClaims.isNotEmpty) {
          try {
            await _foodDb.saveClaims(remoteClaims);
          } catch (_) {}
          return remoteClaims;
        }
      } catch (_) {}
    }

    try {
      return await _foodDb.getClaims();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<AppNotification>> getNotifications() async {
    if (_firestore.isAvailable) {
      try {
        final remote = await _firestore.getNotifications();
        if (remote.isNotEmpty) {
          try {
            await _foodDb.saveNotifications(remote);
          } catch (_) {}
          return remote;
        }
      } catch (_) {}
    }

    try {
      final local = await _foodDb.getNotifications();
      if (local.isNotEmpty) return local;
      final seeds = buildSeedNotifications();
      await _foodDb.saveNotifications(seeds);
      return seeds;
    } catch (_) {
      return buildSeedNotifications();
    }
  }

  @override
  Future<void> markAllNotificationsRead() async {
    try {
      await _foodDb.markAllNotificationsRead();
    } catch (_) {}
  }

  Future<void> _safeCacheFoods(List<Food> foods) async {
    try {
      await _foodDb.saveFoods(foods);
    } catch (_) {}
  }
}
