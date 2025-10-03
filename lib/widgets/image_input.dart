import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';

class ImageInput extends ConsumerStatefulWidget {
  const ImageInput({super.key, required this.onPickImage, this.existingImage});

  final void Function(File image) onPickImage;
  final File? existingImage;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ImageInputState();
}

class _ImageInputState extends ConsumerState<ImageInput> {
  // Default stuff
  File? _selectedImage;

  // NOTE: Windows specific
  List<CameraDescription>? _cameras;
  bool _isLoading = true;
  String? _error;
  late CameraController _controller;
  bool _controllerInitialized = false;
  late Future<void> _initializeControllerFuture;
  XFile? _imageFile;

  void _takePicture() async {
    if (Platform.isWindows) {
      await _initializeControllerFuture;
      final XFile picture = await _controller.takePicture();
      setState(() {
        _selectedImage = File(picture.path);
      });
    } else {
      final imagePicker = ImagePicker();
      final pickedImage = await imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 600,
      );
      // If user took a picture
      if (pickedImage == null) return;
      setState(() {
        _selectedImage = File(pickedImage.path);
      });
    }

    widget.onPickImage(_selectedImage!);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Picture taken')));
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.existingImage != null) {
      _selectedImage = widget.existingImage;
    }
    // if (Platform.isWindows) {
    //   print('Windows specific code');
    //   // _initCameras();
    // }
  }

  @override
  void dispose() {
    // Dispose of the controller when the widget is disposed.
    // if (!_controller.value.isInitialized) {
    //   super.dispose();
    // } else {
    if (_controllerInitialized) {
      _controller.dispose();
    }
    super.dispose();
    // }
  }

  Future<void> _initCameras() async {
    try {
      // Make sure plugins are initialized (only needed once, usually in main())
      WidgetsFlutterBinding.ensureInitialized();

      final cameras = await availableCameras();
      setState(() {
        _cameras = cameras;
        _isLoading = false;
      });
    } on CameraException catch (e) {
      setState(() {
        _error = 'Error fetching cameras: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _cameraDialogBuilder(BuildContext context) async {
    await _initCameras();
    _controller = CameraController(
      // Get a specific camera from the list of available cameras.
      _cameras![0],
      // Define the resolution to use.
      ResolutionPreset.medium,
    );

    // Next, initialize the controller. This returns a Future.
    _initializeControllerFuture = _controller.initialize();
    _controllerInitialized = true;

    return await showDialog<void>(
      context: context,
      fullscreenDialog: true,
      animationStyle: AnimationStyle(),
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Basic dialog title'),
          content: FutureBuilder<void>(
            future: _initializeControllerFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                // If the Future is complete, display the preview.
                return Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: _imageFile == null
                            ? CameraPreview(_controller)
                            : Image.file(
                                File(_imageFile!.path),
                                fit: BoxFit.contain,
                              ),
                      ),
                    ),
                    if (_imageFile != null)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _imageFile =
                                  null; // Clear the image to show camera preview again
                            });
                          },
                          child: const Text('Retake Picture'),
                        ),
                      ),
                  ],
                );
              } else {
                // Otherwise, display a loading indicator.
                return const Center(child: CircularProgressIndicator());
              }
            },
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.labelLarge,
              ),
              child: const Text('Cancel'),
              onPressed: () {
                _controller.dispose();
                Navigator.of(context).pop();
              },
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.labelLarge,
              ),
              label: const Text('Take Picture'),
              icon: const Icon(Icons.camera),
              onPressed: () {
                _takePicture();
                // _controller.dispose();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = TextButton.icon(
      onPressed: () {
        if (Platform.isWindows) {
          _cameraDialogBuilder(context);
        } else {
          _takePicture();
        }
      },
      label: _isLoading
          ? const Text('Loading...')
          : _error != null
          ? Text(_error!)
          : const Text('Take Picture'),
      icon: const Icon(Icons.camera),
    );

    if (_selectedImage != null) {
      content = GestureDetector(
        onTap: () {
          if (Platform.isWindows) {
            if (widget.existingImage == null) {
              _controller.dispose();
            }
            _cameraDialogBuilder(context);
          } else {
            _takePicture();
          }
        },
        child: Image.file(
          _selectedImage!,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          width: 1,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      height: 250,
      width: double.infinity,
      alignment: Alignment.center,
      child: content,
    );
  }
}
