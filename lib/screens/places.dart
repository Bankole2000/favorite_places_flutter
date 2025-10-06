import 'package:favorite_places/models/place.dart';
import 'package:favorite_places/providers/places_provider.dart';
import 'package:favorite_places/screens/new_place.dart';
// import 'package:favorite_places/widgets/place_list_item.dart';
import 'package:favorite_places/widgets/places_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlacesScreen extends ConsumerStatefulWidget {
  const PlacesScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PlacesScreenState();
}

class _PlacesScreenState extends ConsumerState<PlacesScreen> {
  late Future<void> _placesFuture;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _placesFuture = ref.read(favoritePlacesProvider.notifier).loadPlaces();
  }

  @override
  Widget build(BuildContext context) {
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
      body: FutureBuilder(
        future: _placesFuture,
        builder: (ctx, snapshot) =>
            snapshot.connectionState == ConnectionState.waiting
            ? const Center(child: CircularProgressIndicator())
            : PlacesList(places: favoritePlaces),
      ),
    );
  }
}
