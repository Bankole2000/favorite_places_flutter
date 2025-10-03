import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:favorite_places/models/place.dart';

class PlacesProvider extends Notifier<List<Place>> {
  @override
  List<Place> build() {
    return [];
  }

  addPlace(String title, File image, PlaceLocation location) {
    final newPlace = Place(title, image: image, location: location);
    state = [...state, newPlace];
    return true;
  }

  removePlace(Place place) {
    state = state.where((p) => p.id != place.id).toList();
  }

  updatePlace(Place updatedPlace) {
    state = [
      for (final item in state)
        if (item.id == updatedPlace.id) updatedPlace else item,
    ];
  }
}

final favoritePlacesProvider =
    NotifierProvider.autoDispose<PlacesProvider, List<Place>>(
      PlacesProvider.new,
    );
