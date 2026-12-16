import 'dart:io';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/core/theme/theme_provider.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => EditProfilePageState();
}

class EditProfilePageState extends ConsumerState<EditProfilePage> {
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();
  FirebaseAuth? _authOverride;
  FirebaseFirestore? _firestoreOverride;
  FirebaseStorage? _storageOverride;
  FirebaseAuth get _auth => _authOverride ??= FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ??= FirebaseFirestore.instance;
  FirebaseStorage get _storage => _storageOverride ??= FirebaseStorage.instance;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _handlerController = TextEditingController();

  String? profilePicUrl;
  String? userName;
  String? bio;
  String? handler;
  bool _isLoading = true;
  String? _handlerError;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _handlerController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserData() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(user.uid).get();
      
      if (!mounted) return;
      
      setState(() {
        profilePicUrl = userDoc['profilePicUrl'] ?? '';
        userName = userDoc['name'] ?? '';
        bio = userDoc['bio'] ?? '';
        handler = userDoc['handler'] ?? '';
        
        // Set controller values AFTER data is fetched
        _nameController.text = userName!;
        _bioController.text = bio!;
        _handlerController.text = handler!;
        
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching user data: $e')),
      );
    }
  }

  Future<HandlerValidationResult> _validateHandler(String handler) async {
    final localizations = AppLocalizations.of(context);
    if (localizations == null) {
      return HandlerValidationResult(
        isValid: false,
        errorMessage: 'Localization not available',
      );
    }

    // Check for @ symbol
    if (handler.contains('@')) {
      return HandlerValidationResult(
        isValid: false,
        errorMessage: localizations.handlerNoAtSymbol,
      );
    }

    // Check for spaces
    if (handler.contains(' ')) {
      return HandlerValidationResult(
        isValid: false,
        errorMessage: localizations.handlerNoSpaces,
      );
    }

    // Check minimum length
    if (handler.length < 3) {
      return HandlerValidationResult(
        isValid: false,
        // errorMessage: localizations.handlerMinLength,
      );
    }

    // Check if handler is already taken (case-insensitive)
    final currentUser = _auth.currentUser;
    final currentUserId = currentUser?.uid;

    try {
      final QuerySnapshot result = await _firestore
          .collection('users')
          .where('handler', isEqualTo: handler.toLowerCase())
          .get();

      // Check if any user other than current user has this handler
      final isTaken = result.docs.any((doc) => doc.id != currentUserId);
      
      return HandlerValidationResult(
        isValid: !isTaken,
        errorMessage: isTaken ? localizations.handlerAlreadyTaken : null,
      );
    } catch (e) {
      return HandlerValidationResult(
        isValid: false,
        errorMessage: 'Error checking handler availability',
      );
    }
  }

  Future<void> _deleteOldProfilePicture(String? profilePicUrl) async {
    if (profilePicUrl != null && profilePicUrl.isNotEmpty) {
      try {
        Uri uri = Uri.parse(profilePicUrl);
        String decodedPath = Uri.decodeFull(uri.path);
        String fileName =
            decodedPath.substring(decodedPath.lastIndexOf('/') + 1);

        Reference oldFileRef =
            _storage.ref().child('images/profile_pictures/$fileName');

        await oldFileRef.getDownloadURL();
        await oldFileRef.delete();
      } catch (e) {
        if (e is FirebaseException && e.code == 'object-not-found') {
          // File not found, no need to delete
        } else {
          debugPrint('Error deleting old profile picture: $e');
        }
      }
    }
  }

  Future<String?> _uploadImage(XFile image) async {
    try {
      await _deleteOldProfilePicture(profilePicUrl);

      final compressedImage = await _compressImage(image.path);

      String newFileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      Reference newRef =
          _storage.ref().child('images/profile_pictures/$newFileName');

      await newRef.putFile(compressedImage);
      String downloadUrl = await newRef.getDownloadURL();

      User? user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'profilePicUrl': downloadUrl,
        });
      }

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

  Future<File> _compressImage(String imagePath) async {
    final compressedImage = await FlutterImageCompress.compressWithFile(
      imagePath,
      quality: 75,
    );

    if (compressedImage == null) {
      throw Exception("Image compression failed");
    }

    final compressedFile = File(
        '${(await getTemporaryDirectory()).path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await compressedFile.writeAsBytes(compressedImage);

    return compressedFile;
  }

  Future<void> _getImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null && mounted) {
      setState(() {
        _imageFile = image;
      });
      String? imageUrl = await _uploadImage(image);
      if (imageUrl != null && mounted) {
        setState(() {
          profilePicUrl = imageUrl;
        });
      }
    }
  }

  Future<void> _takePhoto() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null && mounted) {
      setState(() {
        _imageFile = image;
      });
      String? imageUrl = await _uploadImage(image);
      if (imageUrl != null && mounted) {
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
        return SafeArea(child: SizedBox(
          height: 120,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(AppLocalizations.of(context)!.camera),
                onTap: () {
                  Navigator.of(context).pop();
                  _takePhoto();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(AppLocalizations.of(context)!.gallery),
                onTap: () {
                  Navigator.of(context).pop();
                  _getImage();
                },
              ),
            ],
          ),
        ));
      },
    );
  }

  Future<void> _updateProfile(String profilePicUrl) async {
    final local = AppLocalizations.of(context);
    final user = _auth.currentUser;
    if (user == null) return;

    final handler = _handlerController.text.trim();
    final name = _nameController.text.trim();
    final bio = _bioController.text.trim();

    // Validate handler first
    final validation = await _validateHandler(handler);
    if (!validation.isValid) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validation.errorMessage!)),
      );
      return;
    }

    try {
      Map<String, dynamic> updateData = {
        'name': name,
        'nameLower': name.toLowerCase(),
        'bio': bio,
        'handler': handler.toLowerCase(),
        if (profilePicUrl.isNotEmpty) 'profilePicUrl': profilePicUrl,
      };

      await _firestore.collection('users').doc(user.uid).update(updateData);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(local!.profileUpdated)),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${local!.errorUpdatingProfile}: $e')),
      );
    }
  }

  void _onHandlerChanged(String value) async {
    // Remove @ symbols and spaces automatically
    if (value.contains('@') || value.contains(' ')) {
      final newValue = value.replaceAll('@', '').replaceAll(' ', '');
      _handlerController.value = _handlerController.value.copyWith(
        text: newValue,
        selection: TextSelection.collapsed(offset: newValue.length),
      );
      return;
    }

    // Validate handler if not empty
    if (value.isNotEmpty) {
      final validation = await _validateHandler(value);
      setState(() {
        _handlerError = validation.isValid ? null : validation.errorMessage;
      });
    } else {
      setState(() => _handlerError = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    
    if (_isLoading) {
      return Scaffold(
        backgroundColor: themeState.isDarkMode
            ? theme.appBarTheme.backgroundColor
            : Colors.white,
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.editProfile),
        ),
        body: const Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    return Scaffold(
      backgroundColor: themeState.isDarkMode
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
                // Profile Image Section
                GestureDetector(
                  onTap: _showImagePicker,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: theme.colorScheme.secondary,
                        child: ClipOval(
                          child: SizedBox(
                            width: 120,
                            height: 120,
                            child: _imageFile != null
                                ? Image.file(
                                    File(_imageFile!.path),
                                    fit: BoxFit.cover,
                                  )
                                : (profilePicUrl != null && profilePicUrl!.isNotEmpty)
                                    ? Image.network(
                                        profilePicUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Center(
                                            child: Text(
                                              userName != null && userName!.isNotEmpty 
                                                ? userName![0].toUpperCase() 
                                                : "?",
                                              style: theme.textTheme.titleLarge?.copyWith(
                                                fontSize: 30,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                    : Center(
                                        child: Text(
                                          userName != null && userName!.isNotEmpty 
                                            ? userName![0].toUpperCase() 
                                            : "?",
                                          style: theme.textTheme.titleLarge?.copyWith(
                                            fontSize: 30,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Name Field
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.name,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: themeState.isDarkMode 
                      ? Colors.grey[800] 
                      : Colors.grey[100],
                  ),
                  style: theme.textTheme.bodyLarge,
                ),
                
                const SizedBox(height: 20),
                
                // Bio Field
                TextFormField(
                  controller: _bioController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.bio,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: themeState.isDarkMode 
                      ? Colors.grey[800] 
                      : Colors.grey[100],
                    alignLabelWithHint: true,
                  ),
                  maxLines: 3,
                  style: theme.textTheme.bodyLarge,
                ),
                
                const SizedBox(height: 20),
                
                // Handler Field
                TextFormField(
                  controller: _handlerController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.handler,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: themeState.isDarkMode 
                      ? Colors.grey[800] 
                      : Colors.grey[100],
                    prefixText: '@',
                    prefixStyle: theme.textTheme.bodyLarge,
                    errorText: _handlerError,
                  ),
                  style: theme.textTheme.bodyLarge,
                  onChanged: _onHandlerChanged,
                ),
                
                const SizedBox(height: 32),
                
                // Update Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await _updateProfile(profilePicUrl ?? '');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.updateProfile,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class HandlerValidationResult {
  final bool isValid;
  final String? errorMessage;

  HandlerValidationResult({
    required this.isValid,
    this.errorMessage,
  });
}