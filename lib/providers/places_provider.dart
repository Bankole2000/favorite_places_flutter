import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:favorite_places/models/place.dart';
import 'package:path_provider/path_provider.dart' as syspaths;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sql;
import 'package:sqflite/sqlite_api.dart';

class PlacesProvider extends Notifier<List<Place>> {
  @override
  List<Place> build() {
    return [];
  }

  Future<Database> _getDatabase() async {
    final dbPath = await sql.getDatabasesPath();
    final db = await sql.openDatabase(
      path.join(dbPath, 'places.db'),
      onCreate: (db, version) {
        // will execute when db is created for the first time
        return db.execute(
          'CREATE TABLE user_places(id Text PRIMARY KEY, title TEXT, image TEXT, lat REAL, lng REAL, address TEXT)',
        );
      },
      version: 1,
    ); // will create db if it does not exist
    return db;
  }

  Future<void> loadPlaces() async {
    final db = await _getDatabase();
    final data = await db.query('user_places');
    final places = data.map(Place.fromDBRow).toList();
    state = places;
  }

  addPlace(String title, File image, PlaceLocation location) async {
    final appDir = await syspaths.getApplicationDocumentsDirectory();
    final filename = path.basename(image.path);
    final copiedImage = await image.copy('${appDir.path}/$filename');
    final newPlace = Place(title, image: copiedImage, location: location);

    final db = await _getDatabase();
    final result = await db.insert('user_places', newPlace.toDBRow());
    print(result);
    if (result > 0) {
      state = [...state, newPlace];
      return true;
    }
  }

  removePlace(Place place) async {
    // TODO: delete place from database
    final db = await _getDatabase();
    final count = await db.delete(
      'user_places',
      where: 'id = ?',
      whereArgs: [place.id],
    );
    print(count);
    if (count > 0) {
      state = state.where((p) => p.id != place.id).toList();
    }
  }

  updatePlace(Place updatedPlace) async {
    // TODO: update place in database
    final db = await _getDatabase();
    final update = await db.update(
      'user_places',
      updatedPlace.toDBRow(),
      where: 'id = ?',
      whereArgs: [updatedPlace.id],
    );
    print(update);
    if (update > 0) {
      state = [
        for (final item in state)
          if (item.id == updatedPlace.id) updatedPlace else item,
      ];
    }
  }
}

final favoritePlacesProvider =
    NotifierProvider.autoDispose<PlacesProvider, List<Place>>(
      PlacesProvider.new,
    );
