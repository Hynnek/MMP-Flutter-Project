import 'package:bloc_test/bloc_test.dart';
import 'package:bungkus_lagi/food/food_bloc.dart';
import 'package:bungkus_lagi/food/food_event.dart';
import 'package:bungkus_lagi/food/food_state.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/services/location_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  group('Food model serialization', () {
    test('fromJson parses camelCase, bool isFree, and numeric distance', () {
      final food = Food.fromJson({
        'id': 'f1',
        'title': 'Nasi Campur Rumahan',
        'sellerName': 'Dapur Bu Rini',
        'category': 'Makanan Berat',
        'image': '',
        'isFree': true,
        'distanceKm': 0.8,
        'remainingPortion': 4,
        'pickupDeadline': '20.00',
        'price': 0,
      });

      expect(food.id, 'f1');
      expect(food.title, 'Nasi Campur Rumahan');
      expect(food.isFree, isTrue);
      expect(food.formattedDistance, '0,8 km');
      expect(food.formattedBadgeLabel, 'GRATIS');
      expect(food.formattedPortions, '4 porsi tersedia');
    });

    test('toMap and fromMap preserve SQLite integer boolean representation', () {
      const original = Food(
        id: 'f2',
        title: 'Roti Sourdough',
        sellerName: 'Bakery Pagi',
        category: 'Roti & Kue',
        image: '',
        isFree: false,
        distanceKm: 1.5,
        remainingPortion: 6,
        pickupDeadline: '21.00',
        price: 15000,
      );

      final map = original.toMap(position: 2);
      expect(map['isFree'], 0);
      expect(map['position'], 2);

      final restored = Food.fromMap(map);
      expect(restored.isFree, isFalse);
      expect(restored.formattedBadgeLabel, 'Rp 15.000');
      expect(restored.title, original.title);
    });

    test('FoodResponse.fromJson parses wrapped foods list', () {
      final response = FoodResponse.fromJson({
        'foods': [
          {
            'id': 'f3',
            'title': 'Soto Ayam',
            'sellerName': 'Warung Pak Slamet',
            'category': 'Makanan Berat',
            'image': '',
            'isFree': 1,
            'distanceKm': '1,9',
            'remainingPortion': '3',
            'pickupDeadline': '21.30',
          },
        ],
      });

      expect(response.foods.length, 1);
      expect(response.foods.first.isFree, isTrue);
      expect(response.foods.first.distanceKm, 1.9);
      expect(response.foods.first.remainingPortion, 3);
    });
  });

  group('LocationService.calculateDistanceKm', () {
    test('returns 0.0 for identical coordinates', () {
      final km = LocationService.calculateDistanceKm(
        startLatitude: -7.2575,
        startLongitude: 112.7521,
        endLatitude: -7.2575,
        endLongitude: 112.7521,
      );
      expect(km, 0.0);
    });

    test('calculates positive distance between Surabaya points', () {
      final km = LocationService.calculateDistanceKm(
        startLatitude: -7.2575,
        startLongitude: 112.7521,
        endLatitude: -7.2698,
        endLongitude: 112.7412,
      );
      expect(km, greaterThan(0.5));
      expect(km, lessThan(5.0));
    });
  });

  group('FoodBloc', () {
    late FakeFoodRepository repository;

    setUp(() {
      repository = FakeFoodRepository();
    });

    blocTest<FoodBloc, FoodState>(
      'loads foods and filters by category',
      build: () => FoodBloc(repository: repository),
      act: (bloc) async {
        bloc.add(const LoadFoods());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const GetFoodsByCategory(category: 'Roti & Kue'));
      },
      expect: () => [
        isA<FoodState>().having((s) => s.status, 'status', FoodStatus.loading),
        isA<FoodState>()
            .having((s) => s.status, 'status', FoodStatus.loaded)
            .having((s) => s.foods.length, 'foods count', 5),
        isA<FoodState>()
            .having((s) => s.selectedCategory, 'category', 'Roti & Kue')
            .having((s) => s.foods.length, 'filtered count', 1)
            .having(
              (s) => s.foods.first.category,
              'first category',
              'Roti & Kue',
            ),
      ],
    );

    blocTest<FoodBloc, FoodState>(
      'claims food portions and updates impact stats',
      build: () => FoodBloc(repository: repository),
      act: (bloc) async {
        bloc.add(const LoadFoods());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ClaimFood(foodId: 'seed-1', portions: 2));
      },
      verify: (bloc) {
        final claimedFood =
            bloc.state.allFoods.firstWhere((f) => f.id == 'seed-1');
        expect(claimedFood.remainingPortion, 2);
        expect(bloc.state.claims.length, 1);
        expect(bloc.state.totalSavedPortions, FoodState.baseCommunityPortions + 2);
        expect(bloc.state.totalWastePreventedKg, FoodState.baseWastePreventedKg + 1);
      },
    );

    blocTest<FoodBloc, FoodState>(
      'adds a new food listing',
      build: () => FoodBloc(repository: repository),
      act: (bloc) async {
        bloc.add(const LoadFoods());
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const AddFood(
            food: Food(
              id: 'new-1',
              title: 'Nasi Goreng Malam',
              sellerName: 'Kos Melati',
              category: 'Makanan Berat',
              image: '',
              isFree: true,
              distanceKm: 0.3,
              remainingPortion: 2,
              pickupDeadline: '22.00',
            ),
          ),
        );
      },
      verify: (bloc) {
        expect(bloc.state.allFoods.any((f) => f.id == 'new-1'), isTrue);
      },
    );
  });
}
