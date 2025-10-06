import 'dart:io';

class PlaceLocation {
  const PlaceLocation({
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

  factory Place.fromDBRow(Map<String, Object?> row) {
    return Place(
      row['title'] as String,
      id: row['id'] as String,
      image: File(row['image'] as String),
      location: PlaceLocation(
        latitude: row['lat'] as double,
        longitude: row['lng'] as double,
        address: row['address'] as String,
      ),
    );
  }

  Map<String, Object?> toDBRow() {
    return {
      'id': id,
      'title': title,
      'image': image.path,
      'lat': location.latitude,
      'lng': location.longitude,
      'address': location.address,
    };
  }
}
