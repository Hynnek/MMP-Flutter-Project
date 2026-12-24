import 'package:equatable/equatable.dart';

class FoodClaim extends Equatable {
  final String id;
  final String foodId;
  final String foodTitle;
  final String sellerName;
  final int portions;
  final String pickupDeadline;
  final DateTime claimedAt;
  final String status;

  const FoodClaim({
    required this.id,
    required this.foodId,
    required this.foodTitle,
    required this.sellerName,
    required this.portions,
    required this.pickupDeadline,
    required this.claimedAt,
    this.status = 'Menunggu Diambil',
  });

  factory FoodClaim.fromJson(Map<String, dynamic> json, {String? idOverride}) {
    DateTime parsedDate = DateTime.now();
    final rawDate = json['claimedAt'] ?? json['timestamp'];
    if (rawDate is DateTime) {
      parsedDate = rawDate;
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else if (rawDate != null) {
      try {
        final dynamic converted = rawDate.toDate();
        if (converted is DateTime) parsedDate = converted;
      } catch (_) {}
    }

    return FoodClaim(
      id: (idOverride ?? json['id'] ?? '').toString(),
      foodId: (json['foodId'] ?? '').toString(),
      foodTitle: (json['foodTitle'] ?? '').toString(),
      sellerName: (json['sellerName'] ?? '').toString(),
      portions: (json['portions'] is num)
          ? (json['portions'] as num).toInt()
          : int.tryParse('${json['portions']}') ?? 1,
      pickupDeadline: (json['pickupDeadline'] ?? '20.00').toString(),
      claimedAt: parsedDate,
      status: (json['status'] ?? 'Menunggu Diambil').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'foodId': foodId,
    'foodTitle': foodTitle,
    'sellerName': sellerName,
    'portions': portions,
    'pickupDeadline': pickupDeadline,
    'claimedAt': claimedAt.toIso8601String(),
    'status': status,
  };

  factory FoodClaim.fromMap(Map<String, dynamic> map) =>
      FoodClaim.fromJson(map);

  Map<String, dynamic> toMap() => toJson();

  @override
  List<Object?> get props => [
    id,
    foodId,
    foodTitle,
    sellerName,
    portions,
    pickupDeadline,
    claimedAt,
    status,
  ];
}
