import 'package:bungkus_lagi/services/location_service.dart';
import 'package:equatable/equatable.dart';

enum LocationStatus { initial, loading, loaded, fallback }

class LocationState extends Equatable {
  final LocationStatus status;
  final UserLocation location;

  const LocationState({
    this.status = LocationStatus.initial,
    this.location = UserLocation.surabayaDefault,
  });

  @override
  List<Object?> get props => [
    status,
    location.latitude,
    location.longitude,
    location.label,
    location.isFallback,
  ];
}
