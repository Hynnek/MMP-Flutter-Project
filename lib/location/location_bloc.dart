import 'package:bloc/bloc.dart';
import 'package:bungkus_lagi/location/location_event.dart';
import 'package:bungkus_lagi/location/location_state.dart';
import 'package:bungkus_lagi/services/location_service.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  LocationBloc({required this._locationService}) : super(const LocationState()) {
    on<FetchCurrentLocation>(_onFetchCurrentLocation);
  }

  final LocationService _locationService;

  Future<void> _onFetchCurrentLocation(
    FetchCurrentLocation event,
    Emitter<LocationState> emit,
  ) async {
    emit(LocationState(status: LocationStatus.loading, location: state.location));
    final location = await _locationService.getCurrentLocation();
    emit(
      LocationState(
        status: location.isFallback
            ? LocationStatus.fallback
            : LocationStatus.loaded,
        location: location,
      ),
    );
  }
}
