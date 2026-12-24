import 'package:bungkus_lagi/data/seed_foods.dart';
import 'package:bungkus_lagi/firestore_service.dart';
import 'package:bungkus_lagi/models/app_notification.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/models/food_claim.dart';
import 'package:bungkus_lagi/services/food_db.dart';
import 'package:flutter/foundation.dart';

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
      } catch (e) {
        debugPrint('ERROR FIRESTORE getFoods: $e');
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
    } catch (e) {
      debugPrint('ERROR SQLITE getFoods: $e');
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

    // 1. Simpan ke SQLite terlebih dahulu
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
    } catch (e) {
      debugPrint('ERROR SQLITE addFood: $e');
    }

    // 2. Baru sinkronkan ke Firestore
    if (_firestore.isAvailable) {
      try {
        await _firestore.addFood(normalized);
      } catch (e) {
        debugPrint('ERROR FIRESTORE addFood: $e');
      }
    }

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

    try {
      await _foodDb.updateFoodPortion(food.id, updatedPortion);
      await _foodDb.insertClaim(claim);
      await _foodDb.insertNotification(notification);
    } catch (e) {
      debugPrint('ERROR SQLITE claimFood: $e');
    }

    if (_firestore.isAvailable) {
      try {
        _firestore.updateFoodPortion(food.id, updatedPortion).catchError((e) {
          debugPrint('ERROR FIRESTORE updateFoodPortion: $e');
        });
        _firestore.addClaim(claim).catchError((e) {
          debugPrint('ERROR FIRESTORE addClaim: $e');
        });
        _firestore.addNotification(notification).catchError((e) {
          debugPrint('ERROR FIRESTORE addNotification: $e');
        });
      } catch (e) {
        debugPrint('ERROR FIRESTORE claimFood: $e');
      }
    }
    return claim;
  }

  @override
  Future<void> deleteFood(String foodId) async {
    // 1. Hapus di SQLite dulu
    try {
      await _foodDb.deleteFood(foodId);
    } catch (e) {
      debugPrint('ERROR SQLITE deleteFood: $e');
    }

    // 2. Baru hapus di Firestore
    if (_firestore.isAvailable) {
      try {
        await _firestore.deleteFood(foodId);
      } catch (e) {
        debugPrint('ERROR FIRESTORE deleteFood: $e');
      }
    }
  }

  @override
  Future<List<FoodClaim>> getClaims() async {
    if (_firestore.isAvailable) {
      try {
        final remoteClaims = await _firestore.getClaims();
        if (remoteClaims.isNotEmpty) {
          try {
            await _foodDb.saveClaims(remoteClaims);
          } catch (e) {
            debugPrint('ERROR SQLITE saveClaims: $e');
          }
          return remoteClaims;
        }
      } catch (e) {
        debugPrint('ERROR FIRESTORE getClaims: $e');
      }
    }

    try {
      return await _foodDb.getClaims();
    } catch (e) {
      debugPrint('ERROR SQLITE getClaims: $e');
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
          } catch (e) {
            debugPrint('ERROR SQLITE saveNotifications: $e');
          }
          return remote;
        }
      } catch (e) {
        debugPrint('ERROR FIRESTORE getNotifications: $e');
      }
    }

    try {
      final local = await _foodDb.getNotifications();
      if (local.isNotEmpty) return local;
      final seeds = buildSeedNotifications();
      await _foodDb.saveNotifications(seeds);
      return seeds;
    } catch (e) {
      debugPrint('ERROR SQLITE getNotifications: $e');
      return buildSeedNotifications();
    }
  }

  @override
  Future<void> markAllNotificationsRead() async {
    try {
      await _foodDb.markAllNotificationsRead();
    } catch (e) {
      debugPrint('ERROR SQLITE markAllNotificationsRead: $e');
    }
  }

  Future<void> _safeCacheFoods(List<Food> foods) async {
    try {
      await _foodDb.saveFoods(foods);
    } catch (e) {
      debugPrint('ERROR SQLITE _safeCacheFoods: $e');
    }
  }
}
