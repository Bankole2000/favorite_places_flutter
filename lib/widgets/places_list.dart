import 'package:favorite_places/models/place.dart';
import 'package:favorite_places/providers/places_provider.dart';
import 'package:favorite_places/screens/new_place.dart';
import 'package:favorite_places/widgets/place_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlacesList extends ConsumerWidget {
  const PlacesList({super.key, required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void editItem(Place place) async {
      final updatedItem = await Navigator.of(context).push<Place>(
        MaterialPageRoute(builder: (ctx) => NewPlaceScreen(place: place)),
      );
      if (updatedItem == null) {
        return;
      }
      // setState(() {

      // });
    }

    if (places.isEmpty) {
      return Center(
        child: Text(
          'No places added yet',
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      );
    }
    return ListView.builder(
      itemCount: places.length,
      itemBuilder: (ctx, index) => Dismissible(
        key: ValueKey(places[index]),
        // Custom dismiss thresholds (optional)
        dismissThresholds: const {
          DismissDirection.startToEnd: 0.3, // Need to swipe 40% for edit
          DismissDirection.endToStart: 0.5, // Need to swipe 60% for delete
        },
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.startToEnd) {
            editItem(places[index]);
            return false;
          } else {
            return true;
          }
        },
        background: _buildSwipeBackground(
          color: Colors.blue,
          icon: Icons.edit,
          alignment: Alignment.centerLeft,
          text: 'Edit',
        ),
        secondaryBackground: _buildSwipeBackground(
          color: Colors.red,
          icon: Icons.delete,
          alignment: Alignment.centerRight,
          text: 'Delete',
        ),
        child: PlaceListItem(place: places[index]),
        onDismissed: (direction) {
          if (direction == DismissDirection.endToStart) {
            ref
                .read(favoritePlacesProvider.notifier)
                .removePlace(places[index]);
          }
          // else if (direction == DismissDirection.endToStart) {
          //   _editItem(places[index]);
          // }
        },
      ),
    );
  }
}

Widget _buildSwipeBackground({
  required Color color,
  required IconData icon,
  required Alignment alignment,
  required String text,
}) {
  return Container(
    color: color,
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 30),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}
