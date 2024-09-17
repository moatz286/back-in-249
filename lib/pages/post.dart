import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../helpers/post_provider.dart';
import '../pages/home.dart';
import '../models/post.dart';

class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostState();
}

class _PostState extends State<PostPage> {
  @override
  void initState() {
    super.initState();
    _pickImage();
  }

  @override
  void dispose() {
    super.dispose();
    _captionController.dispose();
    _locationController.dispose();
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ImagePicker _picker = ImagePicker();
  final uuid = const Uuid();
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final List<XFile> _selectedImages = [];
  late bool _loading = false;

  Future<void> _pickImage() async {
    if (_selectedImages.length >= 10) {
      final List<XFile> newPickedFiles = await _picker.pickMultiImage();
      setState(() {
        if (newPickedFiles.isNotEmpty) {
          _selectedImages.sublist(0, 10).clear();
          _selectedImages.addAll(newPickedFiles);
        }
      });
    } else {
      final List<XFile> pickedFiles = await _picker.pickMultiImage();
      setState(() {
        if (pickedFiles.isNotEmpty) {
          _selectedImages.addAll(pickedFiles);
        }
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> uploadImageToFirebase() async {
    setState(() {
      _loading = true;
    });
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const Home()),
    );
    List<String> downloadUrls = [];
    if (_selectedImages.isEmpty) return;
    for (XFile image in _selectedImages) {
      File file = File(image.path);

      try {
        var result = await FlutterImageCompress.compressWithFile(
          file.absolute.path,
          // minWidth: 500, // you can change this width
          // minHeight: 500, // you can change this height
          quality: 85, // adjust the quality for compression
        );

        // Create a unique filename
        String fileName =
            '${DateTime.now().millisecondsSinceEpoch}.${image.name.split('.').last}';

        // Upload the file to Firebase Storage
        FirebaseStorage storage = FirebaseStorage.instance;
        TaskSnapshot uploadTask =
            await storage.ref('images/posts/$fileName').putData(result!);

        // Get the download URL
        String downloadUrl = await uploadTask.ref.getDownloadURL();
        downloadUrls.add(downloadUrl);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("$e"),
            ),
          );
        }
      }
    }

    final currentUserId = _auth.currentUser!.uid;
    PostModel post = PostModel(
      id: uuid.v4(),
      userId: currentUserId,
      image: downloadUrls,
      caption: _captionController.text,
      location: _locationController.text,
      emojis: {},
      timestamp: DateTime.timestamp(),
    );

    await post.createPost().then((_) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Post Added')));
    });
    setState(() {
      _loading = false;
    });
    PostProvider().fetchPostsForFollowing();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
                onPressed: uploadImageToFirebase,
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : const Text('نشر')),
          )
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _selectedImages.isEmpty ? _pickImage : null,
                  child: SizedBox(
                    height: 400,
                    child: _selectedImages.isEmpty
                        ? const Center(
                            child: Text(
                              'Tap to select images',
                            ),
                          )
                        : ListView(
                            scrollDirection: Axis.horizontal,
                            children: _selectedImages.map((image) {
                              int index = _selectedImages.indexOf(image);
                              return Stack(
                                alignment: Alignment.topRight,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Image.file(
                                      File(image.path),
                                      width: 300,
                                      height: 350,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close,
                                        color: Colors.red),
                                    onPressed: () => _removeImage(index),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _locationController,
                    onSubmitted: (value) => FocusNode().nextFocus,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(
                          Radius.circular(60),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _captionController,
                  decoration: const InputDecoration(
                    labelText: 'Caption',
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
