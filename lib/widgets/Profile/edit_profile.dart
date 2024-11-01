import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart'; // Localization import
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  EditProfilePageState createState() => EditProfilePageState();
}

class EditProfilePageState extends State<EditProfilePage> {
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _handlerController = TextEditingController();

  String? profilePicUrl;
  String? userName;
  String? bio;
  String? handler;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    User? user = _auth.currentUser;
    DocumentSnapshot userDoc =
        await _firestore.collection('users').doc(user!.uid).get();
        if(!mounted) return;
    setState(() {
      profilePicUrl = userDoc['profilePicUrl'];
      userName = userDoc['name'];
      handler = userDoc['handler'];
      _nameController.text = userName!;
      _handlerController.text = handler!;
    });
  }

  Future<String?> _uploadImage(XFile image) async {
    try {
      String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference ref = _storage.ref().child('images/profile_pictures/$fileName');
      await ref.putFile(File(image.path));
      String downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text('${AppLocalizations.of(context)!.profileNotUpdated} $e'),
        ));
      }
      return null;
    }
  }

  Future<void> _getImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _imageFile = image;
      String? imageUrl = await _uploadImage(image);
      if (imageUrl != null) {
        if(!mounted) return;
        setState(() {
          profilePicUrl = imageUrl;
        });
      }
    }
  }

  Future<void> _takePhoto() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      _imageFile = image;
      String? imageUrl = await _uploadImage(image);
      if (imageUrl != null) {
        if(!mounted) return;
        setState(() {
          profilePicUrl = imageUrl;
        });
      }
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SizedBox(
          height: 120,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.camera),
                title: Text(AppLocalizations.of(context)!.camera),
                onTap: () {
                  _takePhoto();
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: Text(AppLocalizations.of(context)!.gallery),
                onTap: () {
                  _getImage();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<bool> _isHandlerTaken(String handler) async {
    final QuerySnapshot result = await _firestore
        .collection('users')
        .where('handler', isEqualTo: handler)
        .get();
    return result.docs.isNotEmpty;
  }

  Future<void> _updateProfile(String profilePicUrl) async {
    User? user = _auth.currentUser;
    if (user == null) return;

    String userId = user.uid;

    Map<String, dynamic> updateData = {
      'name': _nameController.text.toLowerCase(),
      'bio': _bioController.text,
      'handler': _handlerController.text.toLowerCase(),
      'profilePicUrl': profilePicUrl,
    };

    await _firestore.collection('users').doc(userId).update(updateData);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.profileUpdated)),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: themeProvider.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : Colors.white,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.editProfile),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Theme.of(context).primaryTextTheme.titleLarge!.color,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Column(
              children: [
                GestureDetector(
                  onTap: _showImagePicker,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 100,
                        backgroundColor:
                            Theme.of(context).colorScheme.secondary,
                        backgroundImage: _imageFile != null
                            ? NetworkImage(_imageFile!.path)
                            : (profilePicUrl != null &&
                                    profilePicUrl!.isNotEmpty)
                                ? NetworkImage(profilePicUrl!)
                                : null,
                        child: _imageFile == null &&
                                (profilePicUrl == null ||
                                    profilePicUrl!.isEmpty)
                            ? Text(
                                userName != null
                                    ? userName![0].toUpperCase()
                                    : "",
                                style: Theme.of(context).textTheme.titleLarge,
                              )
                            : null,
                      ),
                      const Positioned(
                        top: 25,
                        left: 25,
                        right: 25,
                        bottom: 25,
                        child: Icon(
                          Icons.camera_alt_outlined,
                          color: Colors.black87,
                          size: 50,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.name,
                    labelStyle: Theme.of(context).textTheme.bodyLarge!,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _bioController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.bio,
                    labelStyle: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _handlerController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.handler,
                    labelStyle: Theme.of(context).textTheme.bodyLarge,
                  ),
                  onChanged: (value) => _isHandlerTaken(value),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    await _updateProfile(profilePicUrl ?? '');
                  },
                  child: Text(AppLocalizations.of(context)!.updateProfile),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
