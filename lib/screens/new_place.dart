import 'dart:io';
import 'package:favorite_places/models/place.dart';
import 'package:favorite_places/providers/places_provider.dart';
import 'package:favorite_places/widgets/image_input.dart';
import 'package:favorite_places/widgets/location_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NewPlaceScreen extends ConsumerStatefulWidget {
  const NewPlaceScreen({super.key, this.place});

  final Place? place;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _NewPlaceScreenState();
}

class _NewPlaceScreenState extends ConsumerState<NewPlaceScreen> {
  final _formKey = GlobalKey<FormState>();

  var _id = '';
  var enteredTitle = '';
  File? _selectedImage;
  PlaceLocation? _enteredPlaceLocation;

  @override
  void initState() {
    super.initState();
    if (widget.place != null) {
      _id = widget.place!.id;
      setState(() {
        enteredTitle = widget.place!.title;
        _selectedImage = widget.place!.image;
        _enteredPlaceLocation = widget.place!.location;
      });
    }
  }

  void _savePlace() {
    if (_selectedImage == null) {
      return;
    }
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      if (_id.isEmpty) {
        ref
            .read(favoritePlacesProvider.notifier)
            .addPlace(enteredTitle, _selectedImage!, _enteredPlaceLocation!);
      } else {
        ref
            .read(favoritePlacesProvider.notifier)
            .updatePlace(
              Place(
                enteredTitle,
                id: _id,
                image: _selectedImage!,
                location: _enteredPlaceLocation!,
              ),
            );
      }
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // final placesProvider = ref.watch(favoritePlacesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Add new place')),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  maxLength: 50,
                  initialValue: enteredTitle,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  decoration: const InputDecoration(
                    // label: Text('Place Title'),
                    labelText: 'Place Title',
                    hintText: 'e.g. Home',
                  ),
                  validator: (value) {
                    // display an error message after running validation
                    // should return null if validation succeeded
                    if (value == null ||
                        value.isEmpty ||
                        value.trim().length <= 1 ||
                        value.trim().length > 50) {
                      return 'Must be text of less than 50 characters';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    enteredTitle = value!;
                  },
                ),
                SizedBox(height: 12),
                ImageInput(
                  onPickImage: (image) {
                    _selectedImage = image;
                  },
                  existingImage: _selectedImage,
                ),
                // Image Input
                SizedBox(height: 12),
                LocationInput(
                  onPickLocation: (location) {
                    _enteredPlaceLocation = location;
                  },
                  existingLocation: _enteredPlaceLocation,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        if (_id.isEmpty) {
                          _formKey.currentState!.reset();
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      child: Text(_id.isEmpty ? 'Reset' : 'Cancel'),
                    ),
                    SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: _savePlace,
                      icon: _id.isEmpty
                          ? const Icon(Icons.add)
                          : const Icon(Icons.edit),
                      label: Text(_id.isEmpty ? 'Add Place' : 'Edit Place'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
