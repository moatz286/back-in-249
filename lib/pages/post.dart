import 'dart:io';
import 'package:back_in_249/pages/home.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:uuid/uuid.dart';
import '../models/post.dart';
import '../widgets/loading_page.dart';

class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostState();
}

class _PostState extends State<PostPage> {
  @override
  void initState() {
    super.initState();
    pickImage(ImageSource.gallery);
  }

  File? _imageFile;
  String? _uploadedImageUrl;
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  var uuid = const Uuid();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  late bool _loading = false;

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> uploadImageToFirebase() async {
    setState(() {
      _loading = true;
    });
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
      _loading = false;
    });
    Post post = Post(
      id: uuid.v4(),
      userId: _auth.currentUser!.uid,
      image: downloadUrl,
      caption: _captionController.text,
      location: _locationController.text,
    );

    post.createPost();
    // setState(() {
    // });
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const Home()),
    );
  }

  Widget displaySelectedImage() {
    if (_imageFile != null) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: SizedBox(
          width: double.infinity - 8,
          height: 200,
          child: Image.file(_imageFile!)),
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
        actions: [
          ElevatedButton(
              onPressed: uploadImageToFirebase, child: const Text('نشر'))
        ],
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            SingleChildScrollView(
              child: _loading
                  ? const LoadingPage()
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        displaySelectedImage(),
                        TextField(
                          controller: _locationController,
                          decoration: const InputDecoration(
                            labelText: 'ادخل الموقع الجغرافي',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(25),
                              ),
                            ),
                          ),
                        ),
                        TextField(
                          controller: _captionController,
                          decoration: const InputDecoration(
                              labelText: 'أكتب تعليقاً...'),
                        ),
                        displayUploadedImage(),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
