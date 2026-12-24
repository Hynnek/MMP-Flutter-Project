import 'package:bungkus_lagi/models/app_notification.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/models/food_claim.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore}) : _customFirestore = firestore;

  final FirebaseFirestore? _customFirestore;

  bool get isAvailable => _customFirestore != null || Firebase.apps.isNotEmpty;

  FirebaseFirestore get _db => _customFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get foodsCollection =>
      _db.collection('foods');

  CollectionReference<Map<String, dynamic>> get claimsCollection =>
      _db.collection('claims');

  CollectionReference<Map<String, dynamic>> get notificationsCollection =>
      _db.collection('notifications');

  Stream<List<Food>> getFoodStream() {
    return foodsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Food.fromJson(doc.data(), idOverride: doc.id))
              .toList(),
        );
  }

  Future<List<Food>> getFoods() async {
    final snapshot = await foodsCollection
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => Food.fromJson(doc.data(), idOverride: doc.id))
        .toList();
  }

  Future<Food> addFood(Food food) async {
    final data = food.toJson();
    data['timestamp'] = FieldValue.serverTimestamp();
    if (food.id.isNotEmpty) {
      await foodsCollection.doc(food.id).set(data);
      return food;
    }
    final docRef = await foodsCollection.add(data);
    return food.copyWith(id: docRef.id);
  }

  Future<void> updateFoodPortion(String foodId, int remainingPortion) {
    return foodsCollection.doc(foodId).update({
      'remainingPortion': remainingPortion,
    });
  }

  Future<void> deleteFood(String foodId) {
    return foodsCollection.doc(foodId).delete();
  }

  Future<void> addClaim(FoodClaim claim) async {
    final data = claim.toJson();
    data['timestamp'] = FieldValue.serverTimestamp();
    await claimsCollection.doc(claim.id).set(data);
  }

  Future<List<FoodClaim>> getClaims() async {
    final snapshot = await claimsCollection
        .orderBy('claimedAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => FoodClaim.fromJson(doc.data(), idOverride: doc.id))
        .toList();
  }

  Future<void> addNotification(AppNotification notification) async {
    final data = notification.toJson();
    data['timestamp'] = FieldValue.serverTimestamp();
    await notificationsCollection.doc(notification.id).set(data);
  }

  Future<List<AppNotification>> getNotifications() async {
    final snapshot = await notificationsCollection
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => AppNotification.fromJson(doc.data(), idOverride: doc.id))
        .toList();
  }
}
