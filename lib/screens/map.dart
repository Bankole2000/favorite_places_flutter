import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:favorite_places/models/place.dart';
import 'package:latlong2/latlong.dart';
import 'package:favorite_places/utils/map_color_filter.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({
    super.key,
    this.location = const PlaceLocation(
      latitude: 37.422,
      longitude: -122.084,
      address: '',
    ),
    this.isSelecting = true,
  });

  final PlaceLocation location;
  final bool isSelecting;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  LatLng? _pickedLocation;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.location.address.isEmpty) {
      _pickedLocation = LatLng(
        widget.location.latitude,
        widget.location.longitude,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isSelecting ? 'Pick your Location' : 'Your location',
        ),
        actions: [
          if (widget.isSelecting)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: () {
                Navigator.of(context).pop(_pickedLocation);
              },
            ),
        ],
      ),
      body: Hero(
        tag: 'mapHero',
        child: FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(
              widget.location.latitude,
              widget.location.longitude,
            ),
            initialZoom: 16,
            interactionOptions: InteractionOptions(
              flags: ~InteractiveFlag.doubleTapZoom,
            ),
            onTap: (tapPosition, latlng) {
              print('Tapped location: $latlng');
              print('Tapped position: $tapPosition');
              setState(() {
                if (widget.isSelecting) {
                  _pickedLocation = latlng;
                }
              });
              // You can update state here to store the tapped position
            },
          ),
          children: [
            ColorFiltered(
              colorFilter: ColorFilter.matrix(
                colorAdjustMatrix(
                  saturation: 1.4,
                  brightness: -0.05,
                  contrast: 1.4,
                  luminance: -0.04,
                ),
              ),
              child: TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'dev.fleaflet.flutter_map.example',
              ),
            ),
            MarkerLayer(
              markers: [
                if (_pickedLocation != null || !widget.isSelecting)
                  Marker(
                    point:
                        _pickedLocation ??
                        LatLng(
                          widget.location.latitude,
                          widget.location.longitude,
                        ),
                    child: Icon(
                      Icons.location_pin,
                      size: 30,
                      color: Colors.red,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: widget.isSelecting
          ? FloatingActionButton.extended(
              onPressed: _pickedLocation == null
                  ? null
                  : () {
                      Navigator.of(context).pop(_pickedLocation);
                    },
              label: Text(
                _pickedLocation != null ? 'Save Location' : 'Pick Location',
              ),
              icon: Icon(
                _pickedLocation != null
                    ? Icons.location_on
                    : Icons.location_on_outlined,
              ),
            )
          : null,
    );
  }
}
