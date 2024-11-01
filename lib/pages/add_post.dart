import 'dart:io';
import 'package:back_in_249/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import 'home.dart';
import '../models/image_selection_provider.dart';
import '../models/post.dart';
import '../providers/post_provider.dart';
import '../providers/theme_provider.dart';

class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostState();
}

class _PostState extends State<PostPage> {
  final Uuid uuid = const Uuid();
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  bool _loading = false;
  late List<AssetPathEntity> albums;
  late AssetPathEntity selectedAlbum;
  List<AssetEntity> allAssets = [];

  FocusNode textFieldFocus = FocusNode();
  FocusNode textFieldFocus1 = FocusNode();

  @override
  void initState() {
    super.initState();
    _requestPermission();
  }

  Future<void> _requestPermission() async {
    final result = await PhotoManager.requestPermissionExtend();
    if (!result.isAuth && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)!.photosPermissionDenied)));
      return;
    }
    await _fetchAlbums();
  }

  Future<void> _fetchAlbums() async {
    albums = await PhotoManager.getAssetPathList(type: RequestType.image);
    if (albums.isNotEmpty) {
      if (!mounted) return;
      setState(() {
        selectedAlbum =
            albums.first; // Set the first album as selected initially
      });
      await _fetchAssets();
    }
  }

  Future<void> _fetchAssets() async {
    allAssets = await selectedAlbum.getAssetListRange(start: 0, end: 1000);

    // Optionally reset selected images when fetching new assets
    if (!mounted) return;
    var model = Provider.of<ImageSelectorModel>(context, listen: false);
    model.resetSelection();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _openImagePicker() async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        var model = Provider.of<ImageSelectorModel>(context);
        final themeProvider = Provider.of<ThemeProvider>(context);
        final theme = Theme.of(context);

        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.8,
          child: Column(
            children: [
              // Dropdown for album selection
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: DropdownButton<AssetPathEntity>(
                  isExpanded: true,
                  value: selectedAlbum,
                  items: albums.map((AssetPathEntity album) {
                    return DropdownMenuItem<AssetPathEntity>(
                      value: album,
                      child: Text(album.name),
                    );
                  }).toList(),
                  onChanged: (value) async {
                    if (value != null && mounted) {
                      (() {
                        selectedAlbum = value;
                      });
                      await _fetchAssets();
                    }
                  },
                ),
              ),
              Expanded(
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 1,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                        itemCount: allAssets.length,
                        itemBuilder: (context, index) {
                          if (index >= allAssets.length) {
                            return Container(); // Handle out-of-bound cases
                          }
                          var assetEntity = allAssets[index];
                          bool isSelected =
                              model.isImageSelected(assetEntity.id);
                          bool isDisabled = model.isMaxImagesReached();

                          return GestureDetector(
                            onTap: isDisabled
                                ? null
                                : () async {
                                    var file = await assetEntity.file;

                                    if (file != null) {
                                      model.toggleImage(
                                          assetEntity.id, XFile(file.path));
                                    }
                                  },
                            child: Stack(
                              alignment: Alignment.topLeft,
                              children: [
                                FutureBuilder<File?>(
                                  future: assetEntity.file,
                                  builder: (context, snapshot) {
                                    if (snapshot.hasError ||
                                        snapshot.data == null) {
                                      return Container(color: Colors.grey);
                                    }
                                    final file = snapshot.data!;

                                    return Opacity(
                                      opacity: isDisabled ? 0.5 : 1.0,
                                      child: Padding(
                                        padding: isSelected
                                            ? const EdgeInsets.all(8.0)
                                            : const EdgeInsets.all(0),
                                        child: Image.file(
                                          file,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                isSelected
                                    ? Icon(Icons.check_circle,
                                        color: themeProvider.isDarkMode
                                            ? theme.appBarTheme.backgroundColor
                                            : theme.textTheme.bodyLarge?.color)
                                    : const Icon(Icons.radio_button_unchecked,
                                        color: Colors.white),
                              ],
                            ),
                          );
                        }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _uploadImages() async {
    var model = Provider.of<ImageSelectorModel>(context, listen: false);
    if (!mounted) return;
    setState(() {
      textFieldFocus.unfocus();
      textFieldFocus1.unfocus();
      _loading = true;
    });

    if (model.selectedImages.isEmpty) {
      _showSnackbar(AppLocalizations.of(context)!.noImagesSelected);
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
      return;
    }

    List<String> downloadUrls = [];

    for (XFile image in model.selectedImages) {
      File file = File(image.path);
      try {
        var result = await FlutterImageCompress.compressWithFile(
          file.path,
          minWidth: 500,
          minHeight: 500,
          quality: 85,
        );

        String fileName =
            '${DateTime.now().millisecondsSinceEpoch}.${image.name.split('.').last}';
        TaskSnapshot uploadTask = await FirebaseStorage.instance
            .ref('images/posts/$fileName')
            .putData(result!);
        String downloadUrl = await uploadTask.ref.getDownloadURL();
        downloadUrls.add(downloadUrl);
      } catch (e) {
        if (!mounted) return;
        _showSnackbar(AppLocalizations.of(context)!.errorUploadingImage(e));
      }
    }

    final currentUserId = FirebaseAuth.instance.currentUser!.uid;
    if (!mounted) return;
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    PostModel post = PostModel(
      id: uuid.v4(),
      userId: currentUserId,
      image: downloadUrls,
      caption: _captionController.text,
      location: _locationController.text,
      emojis: {},
      timestamp: Timestamp.now(),
      totalReactions: 0,
    );

    await postProvider.addPost(post);
    _captionController.clear();
    _locationController.clear();
    model.selectedImages.clear();
    await postProvider.fetchPosts().then((_) {
      if (!mounted) return;
      _showSnackbar(AppLocalizations.of(context)!.postAdded);
    });

    if (!mounted) return;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (ctx) => const Home()));
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildTextField(TextEditingController controller, String labelText,
      {bool isCaption = false}) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);

    return TextField(
      controller: controller,
      focusNode: isCaption ? textFieldFocus1 : textFieldFocus,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: TextStyle(
            color: themeProvider.isDarkMode
                ? theme.canvasColor
                : theme.appBarTheme.backgroundColor),
        border: OutlineInputBorder(
            borderSide: BorderSide(color: theme.cardColor),
            borderRadius: BorderRadius.circular(30)),
        filled: true,
        fillColor: themeProvider.isDarkMode
            ? Colors.white70
            : Theme.of(context).colorScheme.secondary.withOpacity(0.1),
      ),
      maxLines: isCaption ? 3 : 1,
    );
  }

  Widget _buildImageCarousel() {
    var model = Provider.of<ImageSelectorModel>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    return model.selectedImages.isEmpty
        ? Center(
            child: Text(
            AppLocalizations.of(context)!.noImagesSelected,
            style: TextStyle(
                color: themeProvider.isDarkMode
                    ? theme.canvasColor
                    : theme.appBarTheme.backgroundColor,
                fontSize: 18),
          ))
        : CarouselSlider(
            items: model.selectedImagesMap.map((entry) {
              String assetId = entry.keys.first; // Get the asset ID
              XFile image = entry[assetId]!; // Get the XFile using the assetId

              return Stack(
                alignment: Alignment.topRight,
                children: [
                  SizedBox(
                    height: 400,
                    width: double.infinity,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.file(
                        File(image.path),
                        width: double.infinity,
                        fit: BoxFit.fitHeight,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () => _removeImage(assetId, image),
                  ),
                ],
              );
            }).toList(),
            options: CarouselOptions(
              height: 400,
              autoPlay: false,
              enableInfiniteScroll: false,
              enlargeCenterPage: true,
              viewportFraction: 1,
            ),
          );
  }

  void _removeImage(String assetId, XFile image) {
    var model = Provider.of<ImageSelectorModel>(context, listen: false);
    model.toggleImage(assetId, image); // Toggle the image out
  }

  @override
  Widget build(BuildContext context) {
    var model = Provider.of<ImageSelectorModel>(context);
    final localizations = AppLocalizations.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: themeProvider.isDarkMode
          ? theme.appBarTheme.backgroundColor
          : theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(localizations!.addPost),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_album),
            onPressed: _loading ? null : _openImagePicker,
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: _loading || model.selectedImages.isEmpty
                  ? null
                  : _uploadImages,
              child: Text(localizations.postButton),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GestureDetector(
                      onTap: _loading ? null : _openImagePicker,
                      child: Container(
                        height: 400,
                        color: themeProvider.isDarkMode
                            ? Colors.white60
                            : theme.scaffoldBackgroundColor,
                        child: _buildImageCarousel(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(_locationController,
                        AppLocalizations.of(context)!.location),
                    const SizedBox(height: 16),
                    _buildTextField(_captionController,
                        AppLocalizations.of(context)!.caption,
                        isCaption: true),
                  ],
                ),
                _loading ? const Center(child: LoadingIndicator()) : const SizedBox(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
