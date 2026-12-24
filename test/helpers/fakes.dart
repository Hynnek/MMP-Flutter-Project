import 'package:bungkus_lagi/data/seed_foods.dart';
import 'package:bungkus_lagi/models/app_notification.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/models/food_claim.dart';
import 'package:bungkus_lagi/repositories/food_repository.dart';
import 'package:bungkus_lagi/services/gemini_service.dart';
import 'package:bungkus_lagi/services/location_service.dart';

class FakeFoodRepository implements FoodRepository {
  FakeFoodRepository({
    List<Food>? initialFoods,
    List<FoodClaim>? initialClaims,
    List<AppNotification>? initialNotifications,
  })  : foods = List<Food>.from(initialFoods ?? buildSeedFoods()),
        claims = List<FoodClaim>.from(initialClaims ?? const []),
        notifications = List<AppNotification>.from(
          initialNotifications ?? buildSeedNotifications(),
        );

  final List<Food> foods;
  final List<FoodClaim> claims;
  final List<AppNotification> notifications;

  @override
  bool get isRemoteConnected => false;

  @override
  Future<List<Food>> getFoods({bool forceRefresh = false}) async {
    return List<Food>.from(foods);
  }

  @override
  Future<Food> addFood(Food food) async {
    foods.insert(0, food);
    return food;
  }

  @override
  Future<FoodClaim> claimFood({
    required Food food,
    required int portions,
  }) async {
    final idx = foods.indexWhere((f) => f.id == food.id);
    if (idx != -1) {
      foods[idx] = foods[idx].copyWith(
        remainingPortion: (foods[idx].remainingPortion - portions).clamp(0, 999),
      );
    }
    final claim = FoodClaim(
      id: 'fake-claim-${claims.length + 1}',
      foodId: food.id,
      foodTitle: food.title,
      sellerName: food.sellerName,
      portions: portions,
      pickupDeadline: food.pickupDeadline,
      claimedAt: DateTime(2026, 12, 24, 10, 0),
    );
    claims.insert(0, claim);
    return claim;
  }

  @override
  Future<void> deleteFood(String foodId) async {
    foods.removeWhere((f) => f.id == foodId);
  }

  @override
  Future<List<FoodClaim>> getClaims() async => List<FoodClaim>.from(claims);

  @override
  Future<List<AppNotification>> getNotifications() async =>
      List<AppNotification>.from(notifications);

  @override
  Future<void> markAllNotificationsRead() async {
    for (var i = 0; i < notifications.length; i++) {
      notifications[i] = notifications[i].copyWith(isRead: true);
    }
  }
}

class FakeLocationService extends LocationService {
  @override
  Future<UserLocation> getCurrentLocation() async =>
      UserLocation.surabayaDefault;
}

class FakeGeminiService extends GeminiService {
  FakeGeminiService() : super(apiKey: 'fake-key');

  @override
  Future<String> generateText(String prompt) async {
    return 'Simpan di wadah tertutup dalam kulkas dan panaskan kembali sebelum dikonsumsi.';
  }
}
