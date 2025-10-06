import 'dart:io';
import 'dart:convert';
import 'package:favorite_places/screens/map.dart';
import 'package:favorite_places/utils/map_color_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:favorite_places/models/place.dart';

class LocationInput extends ConsumerStatefulWidget {
  const LocationInput({
    super.key,
    required this.onPickLocation,
    this.existingLocation,
  });

  final void Function(PlaceLocation location) onPickLocation;
  final PlaceLocation? existingLocation;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LocationInputState();
}

class _LocationInputState extends ConsumerState<LocationInput> {
  PlaceLocation? _pickedLocation;
  double? lat;
  double? lng;
  var _isGettingLocation = false;

  // String get locationImage {
  //   if (_pickedLocation == null) {
  //     return '';
  //   }
  //   final lat = _pickedLocation!.latitude;
  //   final lng = _pickedLocation!.longitude;
  //   return '';
  // }

  @override
  void initState() {
    super.initState();
    if (widget.existingLocation != null) {
      _pickedLocation = widget.existingLocation;
    }
  }

  void _getCurrentLocation() async {
    Location location = Location();

    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;
    // For Windows
    LocationPermission permission;
    Position position;

    if (Platform.isWindows) {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
    } else {
      serviceEnabled = await location.serviceEnabled();
    }
    if (!serviceEnabled) {
      if (!Platform.isWindows) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          return;
        }
      } else {
        return Future.error('Location services are disabled.');
      }
    }

    if (Platform.isWindows) {
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // Permissions are denied, next time you could try
          // requesting permissions again (this is also where
          // Android's shouldShowRequestPermissionRationale
          // returned true. According to Android guidelines
          // your App should show an explanatory UI now.
          return Future.error('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Permissions are denied forever, handle appropriately.
        return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.',
        );
      }
      setState(() {
        _isGettingLocation = true;
      });

      position = await Geolocator.getCurrentPosition();
      setState(() {
        _isGettingLocation = false;
      });
      lat = position.latitude;
      lng = position.longitude;
    } else {
      permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          return;
        }
      }
      setState(() {
        _isGettingLocation = true;
      });
      locationData = await location.getLocation();
      lat = locationData.latitude;
      lng = locationData.longitude;
    }
    if (lat != null && lng != null) {
      saveLocation(lat!, lng!);
    }
  }

  void saveLocation(double latitude, double longitude) async {
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse?lat=$latitude&lon=$longitude&format=json',
    );
    print(url);
    final response = await http.get(
      url,
      headers: {
        'User-Agent': 'favorite_places/1.0.0 (Flutter; Android)',
        'Referer':
            'https://favorite_places.local/home', // or any string that makes sense
      },
    );
    print(response.body);
    final resData = json.decode(response.body);
    print(resData);
    setState(() {
      _pickedLocation = PlaceLocation(
        latitude: double.parse(resData['lat']),
        longitude: double.parse(resData['lon']),
        address: resData['display_name'],
      );
      _isGettingLocation = false;
    });
    widget.onPickLocation(_pickedLocation!);
  }

  void _selectOnMap() async {
    final pickedLocation = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (ctx) => MapScreen(
          location:
              _pickedLocation ??
              PlaceLocation(latitude: 37.422, longitude: -122.084, address: ''),
        ),
      ),
    );
    if (pickedLocation == null) return;
    setState(() {
      _isGettingLocation = true;
    });

    saveLocation(pickedLocation.latitude, pickedLocation.longitude);
  }

  @override
  Widget build(BuildContext context) {
    Widget previewContent = Text(
      'No Location selected',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );

    if (_isGettingLocation) {
      previewContent = const CircularProgressIndicator();
    }

    if (_pickedLocation != null) {
      previewContent = Hero(
        tag: 'mapHero',
        child: FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(
              _pickedLocation!.latitude,
              _pickedLocation!.longitude,
            ),
            initialZoom: 16,
            interactionOptions: InteractionOptions(
              flags: ~InteractiveFlag.doubleTapZoom,
            ),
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
                Marker(
                  point: LatLng(
                    _pickedLocation!.latitude,
                    _pickedLocation!.longitude,
                  ),
                  child: Icon(Icons.location_pin, size: 30, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        Container(
          height: 170,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          child: previewContent,
        ),
        SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: _getCurrentLocation,
              icon: const Icon(Icons.location_on),
              label: const Text('Get Current Location'),
            ),
            TextButton.icon(
              onPressed: _selectOnMap,
              icon: const Icon(Icons.map),
              label: const Text('Select on Map'),
            ),
          ],
        ),
      ],
    );
  }
}
