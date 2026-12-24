import 'package:equatable/equatable.dart';

typedef FoodItm = Food;

class FoodResponse extends Equatable {
  final List<FoodItm> foods;

  const FoodResponse({required this.foods});

  factory FoodResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['foods'] ?? json['items'] ?? json['data'] ?? const [];
    final items = (rawList as List)
        .whereType<Map<String, dynamic>>()
        .map(Food.fromJson)
        .toList();
    return FoodResponse(foods: items);
  }

  Map<String, dynamic> toJson() => {
    'foods': foods.map((item) => item.toJson()).toList(),
  };

  @override
  List<Object?> get props => [foods];
}

class Food extends Equatable {
  final String id;
  final String title;
  final String sellerName;
  final String category;
  final String image;
  final bool isFree;
  final double distanceKm;
  final int remainingPortion;
  final String pickupDeadline;
  final String description;
  final String pickupAddress;
  final double price;
  final double latitude;
  final double longitude;
  final DateTime? createdAt;

  const Food({
    required this.id,
    required this.title,
    required this.sellerName,
    required this.category,
    required this.image,
    required this.isFree,
    required this.distanceKm,
    required this.remainingPortion,
    required this.pickupDeadline,
    this.description = '',
    this.pickupAddress = 'Surabaya, Jawa Timur',
    this.price = 0,
    this.latitude = -7.2575,
    this.longitude = 112.7521,
    this.createdAt,
  });

  static const List<String> categories = [
    'Semua',
    'Makanan Berat',
    'Roti & Kue',
    'Buah & Sayur',
    'Minuman',
  ];

  String get formattedDistance {
    final formatted = distanceKm.toStringAsFixed(1).replaceAll('.', ',');
    return '$formatted km';
  }

  String get formattedBadgeLabel {
    if (isFree || price <= 0) return 'GRATIS';
    final intPrice = price.round();
    final digits = intPrice.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final fromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  String get formattedPortions => '$remainingPortion porsi tersedia';

  bool get isAvailable => remainingPortion > 0;

  Food copyWith({
    String? id,
    String? title,
    String? sellerName,
    String? category,
    String? image,
    bool? isFree,
    double? distanceKm,
    int? remainingPortion,
    String? pickupDeadline,
    String? description,
    String? pickupAddress,
    double? price,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
  }) {
    return Food(
      id: id ?? this.id,
      title: title ?? this.title,
      sellerName: sellerName ?? this.sellerName,
      category: category ?? this.category,
      image: image ?? this.image,
      isFree: isFree ?? this.isFree,
      distanceKm: distanceKm ?? this.distanceKm,
      remainingPortion: remainingPortion ?? this.remainingPortion,
      pickupDeadline: pickupDeadline ?? this.pickupDeadline,
      description: description ?? this.description,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      price: price ?? this.price,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory Food.fromJson(Map<String, dynamic> json, {String? idOverride}) {
    return Food(
      id: (idOverride ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? json['ttl'] ?? '').toString(),
      sellerName: (json['sellerName'] ?? json['seller_name'] ?? 'Komunitas')
          .toString(),
      category: (json['category'] ?? 'Makanan Berat').toString(),
      image: (json['image'] ?? json['imageUrl'] ?? '').toString(),
      isFree: _parseBool(json['isFree'] ?? json['is_free'], defaultValue: true),
      distanceKm: _parseDouble(
        json['distanceKm'] ?? json['distance_km'],
        defaultValue: 0.0,
      ),
      remainingPortion: _parseInt(
        json['remainingPortion'] ?? json['remaining_portion'],
        defaultValue: 1,
      ),
      pickupDeadline:
          (json['pickupDeadline'] ?? json['pickup_deadline'] ?? '20.00')
              .toString(),
      description: (json['description'] ?? '').toString(),
      pickupAddress:
          (json['pickupAddress'] ?? json['pickup_address'] ?? 'Surabaya')
              .toString(),
      price: _parseDouble(json['price'], defaultValue: 0.0),
      latitude: _parseDouble(json['latitude'] ?? json['lat'],
          defaultValue: -7.2575),
      longitude: _parseDouble(json['longitude'] ?? json['lng'],
          defaultValue: 112.7521),
      createdAt: _parseDate(json['createdAt'] ?? json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'sellerName': sellerName,
      'category': category,
      'image': image,
      'isFree': isFree,
      'distanceKm': distanceKm,
      'remainingPortion': remainingPortion,
      'pickupDeadline': pickupDeadline,
      'description': description,
      'pickupAddress': pickupAddress,
      'price': price,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory Food.fromMap(Map<String, dynamic> map) => Food.fromJson(map);

  Map<String, dynamic> toMap({int position = 0}) {
    return {
      'id': id,
      'title': title,
      'sellerName': sellerName,
      'category': category,
      'image': image,
      'isFree': isFree ? 1 : 0,
      'distanceKm': distanceKm,
      'remainingPortion': remainingPortion,
      'pickupDeadline': pickupDeadline,
      'description': description,
      'pickupAddress': pickupAddress,
      'price': price,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
      'position': position,
    };
  }

  static bool _parseBool(dynamic value, {required bool defaultValue}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
    return defaultValue;
  }

  static double _parseDouble(dynamic value, {required double defaultValue}) {
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.replaceAll(',', '.')) ?? defaultValue;
    }
    return defaultValue;
  }

  static int _parseInt(dynamic value, {required int defaultValue}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    try {
      final dynamic converted = value.toDate();
      if (converted is DateTime) return converted;
    } catch (_) {}
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    title,
    sellerName,
    category,
    image,
    isFree,
    distanceKm,
    remainingPortion,
    pickupDeadline,
    description,
    pickupAddress,
    price,
    latitude,
    longitude,
    createdAt,
  ];
}
