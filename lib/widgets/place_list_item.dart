import 'package:favorite_places/models/place.dart';
import 'package:favorite_places/screens/place_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlaceListItem extends ConsumerWidget {
  const PlaceListItem({super.key, required this.place});

  final Place place;

  void selectPlace(BuildContext context, Place place) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => PlaceDetailsScreen(
          place: place,
          // onToggleFavorite: onToggleFavorite
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      // isThreeLine: true,
      contentPadding: EdgeInsets.all(12),
      leading: Hero(
        tag: place.id,
        child: CircleAvatar(
          radius: 26,
          backgroundImage: FileImage(place.image),
        ),
      ),
      visualDensity: VisualDensity(),
      key: ValueKey(place.id),
      title: Text(
        place.title,
        style: Theme.of(context).textTheme.titleMedium!.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        place.location.address,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
      onTap: () {
        selectPlace(context, place);
      },
    );
    // Padding(
    //   padding: EdgeInsetsGeometry.symmetric(vertical: 10, horizontal: 20),
    //   child: Row(
    //     crossAxisAlignment: CrossAxisAlignment.center,
    //     children: [
    //       Container(height: 30, width: 30, color: place.category.color),
    //       SizedBox(width: 40),
    //       Text(place.title, style: TextStyle(fontSize: 20)),
    //       Spacer(),
    //       Text(place.quantity.toString(), style: TextStyle(fontSize: 20)),
    //     ],
    //   ),
    // );
  }
}
