import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

class UploadImage extends StatefulWidget {
  const UploadImage({super.key});

  @override
  State<UploadImage> createState() => _UploadImageState();
}

class _UploadImageState extends State<UploadImage> {
  File? _imageFile;
  String? _uploadedImageUrl;
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  String _selectedLocation = ''; // Store the selected location

  Future<List<String>> yourLocationSearchMethod(String pattern) async {
    try {
      List<Location> locations = await locationFromAddress(pattern);
      List<String> locationNames =
          locations.map((location) => location).cast<String>().toList();
      return locationNames;
    } catch (e) {
      print('Error fetching locations: $e');
      return [];
    }
  }

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
      // String imageUrl = await uploadImageToFirebase(imageFile);
      // DataService.addPost();
    }
  }

  Future<void> uploadImageToFirebase() async {
    if (_imageFile == null) {
      return;
    }

    Reference storageRef = FirebaseStorage.instance
        .ref()
        .child('images/${DateTime.now().millisecondsSinceEpoch}.jpg');

    await storageRef.putFile(_imageFile!);

    String downloadUrl = await storageRef.getDownloadURL();

    setState(() {
      _uploadedImageUrl = downloadUrl;
    });
  }

  Widget displaySelectedImage() {
    if (_imageFile != null) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Image.file(_imageFile!),
      );
    } else {
      return const SizedBox();
    }
  }

  Widget displayUploadedImage() {
    if (_uploadedImageUrl != null) {
      return CachedNetworkImage(
        imageUrl: _uploadedImageUrl!,
        placeholder: (context, url) => const CircularProgressIndicator(),
        errorWidget: (context, url, error) => const Icon(Icons.error),
      );
    } else {
      return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Uploader'),
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            displaySelectedImage(),
            ElevatedButton(
              onPressed: () => pickImage(ImageSource.gallery),
              child: const Text('Pick Image'),
            ),
            _imageFile == null
                ? const SizedBox()
                : ElevatedButton(
                    onPressed: uploadImageToFirebase,
                    child: const Text('Upload Image'),
                  ),
            TextField(
              controller: _captionController,
              decoration: const InputDecoration(labelText: 'Caption'),
            ),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Location'),
            ),
            TypeAheadField(
              suggestionsCallback: (pattern) async {
                return yourLocationSearchMethod(pattern);
              },
              itemBuilder: (context, suggestion) {
                return ListTile(
                  title: Text(suggestion),
                );
              },
              onSelected: (suggestion) {
                setState(() {
                  _selectedLocation = suggestion;
                });
              },
            ),
            displayUploadedImage(),
          ],
        ),
      ),
    );
  }
}
