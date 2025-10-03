import 'dart:io';

class PlaceLocation {
  PlaceLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });
  final double latitude;
  final double longitude;
  final String address;
}

class Place {
  final String id;
  final String title;
  final File image;
  final PlaceLocation location;

  Place(this.title, {String? id, required this.image, required this.location})
    : id = id ?? DateTime.now().toString();
}
