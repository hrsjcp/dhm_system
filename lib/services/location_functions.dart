import 'package:geolocator/geolocator.dart';

Future<Position> GetCurrentLocation() async {
  bool serviceEnabled;
  LocationPermission permission;

  // Check if GPS is enabled
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return Future.error('Location services are disabled.');
  }

  // Check permissions
  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return Future.error('Location permissions are denied.');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    return Future.error(
        'Location permissions are permanently denied, cannot request.');
  }

  // Get the current location
  return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high);
}