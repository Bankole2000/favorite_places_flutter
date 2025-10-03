import 'package:favorite_places/models/place.dart';
import 'package:favorite_places/providers/places_provider.dart';
import 'package:favorite_places/screens/new_place.dart';
// import 'package:favorite_places/widgets/place_list_item.dart';
import 'package:favorite_places/widgets/places_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlacesScreen extends ConsumerWidget {
  const PlacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void addItem() async {
      final updatedItem = await Navigator.of(
        context,
      ).push<Place>(MaterialPageRoute(builder: (ctx) => NewPlaceScreen()));
      if (updatedItem == null) {
        return;
      }
    }

    final favoritePlaces = ref.watch(favoritePlacesProvider);
    // final placesNotifier = ref.read(favoritePlacesProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Places'),
        backgroundColor: Colors.black,
        actions: [IconButton(onPressed: addItem, icon: const Icon(Icons.add))],
      ),
      body: PlacesList(places: favoritePlaces),
    );
  }
}
