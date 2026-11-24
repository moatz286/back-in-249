import 'dart:io';
import 'package:back_in_249/providers/album_provider.dart';
import 'package:back_in_249/widgets/loading.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:uuid/uuid.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'home.dart';
import '../providers/image_selection_provider.dart';
import '../models/post.dart';
import '../providers/post_provider.dart';
import '../providers/theme_provider.dart';

class AddPostPage extends ConsumerStatefulWidget {
  const AddPostPage({super.key});

  @override
  ConsumerState<AddPostPage> createState() => _PostState();
}

class _PostState extends ConsumerState<AddPostPage> {
  final Uuid uuid = const Uuid();
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final ItemScrollController _albumScrollController = ItemScrollController();
  final ItemPositionsListener _albumPositionsListener =
      ItemPositionsListener.create();

  bool _loading = false;
  final Map<String, Uint8List> _thumbnailCache = {};
  FocusNode textFieldFocus = FocusNode();
  FocusNode textFieldFocus1 = FocusNode();

  @override
  void dispose() {
    _captionController.dispose();
    _locationController.dispose();
    textFieldFocus.dispose();
    textFieldFocus1.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!kIsWeb) {
        // Only request album permission on mobile
        ref.read(albumProvider.notifier).requestPermission();
      }
    });
  }

  Future<void> _openImagePicker() async {
    if (kIsWeb) {
      // Web implementation - use file picker directly
      await _pickImagesWeb();
      return;
    }

    // Mobile implementation - show album picker
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final imageSelectorState = ref.watch(imageSelectorProvider);
            final imagesProvider = ref.read(imageSelectorProvider.notifier);
            final albumState = ref.watch(albumProvider);
            final albumNotifier = ref.read(albumProvider.notifier);

            final themeState = ref.watch(themeProvider);
            final theme = Theme.of(context);
            final localizations = AppLocalizations.of(context);

            // Sort albums to put Camera folder first
            List<dynamic> sortedAlbums = [...albumState.albums];
            if (!kIsWeb) {
              sortedAlbums.sort((a, b) {
                if (a.name.toLowerCase().contains('camera')) return -1;
                if (b.name.toLowerCase().contains('camera')) return 1;
                return 0;
              });
            }

            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.8,
              child: albumState.isAuth || kIsWeb
                  ? Column(
                      children: [
                        if (!kIsWeb) // Hide album list on web
                          SizedBox(
                            height: 65,
                            child: ScrollablePositionedList.builder(
                              itemScrollController: _albumScrollController,
                              itemPositionsListener: _albumPositionsListener,
                              scrollDirection: Axis.horizontal,
                              itemCount: sortedAlbums.length,
                              itemBuilder: (context, index) {
                                final album = sortedAlbums[index];
                                bool isSelected =
                                    album == albumState.selectedAlbum;
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8.0),
                                  child: ChoiceChip(
                                    label: Text(album.name),
                                    selected: isSelected,
                                    onSelected: (selected) async {
                                      if (selected && mounted) {
                                        await albumNotifier.selectAlbum(album);
                                      }
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        Expanded(
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              kIsWeb
                                  ? _buildWebImagePicker(imagesProvider, themeState, theme)
                                  : _buildMobileImageGrid(albumState, imageSelectorState, imagesProvider, themeState, theme),
                            ],
                          ),
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(localizations!.albumPermissionDenied,
                                style: TextStyle(
                                  color: themeState.isDarkMode
                                      ? theme.canvasColor
                                      : theme.appBarTheme.backgroundColor,
                                  fontSize: 18,
                                )),
                            IconButton(
                                onPressed: () {
                                  ref
                                      .read(albumProvider.notifier)
                                      .requestPermission();
                                },
                                icon: Icon(Icons.filter))
                          ],
                        ),
                      ),
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildWebImagePicker(ImageSelectorNotifier imagesProvider, ThemeState themeState, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library,
            size: 64,
            color: themeState.isDarkMode ? theme.canvasColor : theme.appBarTheme.backgroundColor,
          ),
          const SizedBox(height: 16),
          Text(
            'Select images from your device',
            style: TextStyle(
              color: themeState.isDarkMode ? theme.canvasColor : theme.appBarTheme.backgroundColor,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _pickImagesWeb,
            child: const Text('Choose Images'),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileImageGrid(AlbumState albumState, ImageSelectorState imageSelectorState, 
                              ImageSelectorNotifier imagesProvider, ThemeState themeState, ThemeData theme) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: albumState.assets.length,
      itemBuilder: (context, index) {
        if (index >= albumState.assets.length) {
          return Container();
        }
        final asset = albumState.assets[index];
        bool isSelected = imageSelectorState.isImageSelected(asset.id);
        bool isDisabled = imageSelectorState.isMaxImagesReached();

        return GestureDetector(
          onTap: isDisabled ? null : () async {
            var file = await asset.file;
            if (file != null) {
              imagesProvider.toggleImage(asset.id, XFile(file.path));
            }
          },
          child: Stack(
            alignment: Alignment.topLeft,
            children: [
              FutureBuilder<Uint8List?>(
                future: _thumbnailCache[asset.id] != null
                    ? Future.value(_thumbnailCache[asset.id])
                    : asset.thumbnailDataWithSize(const ThumbnailSize(200, 200)).then((data) {
                        if (data != null) {
                          _thumbnailCache[asset.id] = data;
                        }
                        return data;
                      }),
                builder: (context, snapshot) {
                  if (snapshot.hasError || snapshot.data == null) {
                    return Container(color: Colors.grey);
                  }
                  final thumbnail = snapshot.data!;

                  return Opacity(
                    opacity: isDisabled ? 0.5 : 1.0,
                    child: Padding(
                      padding: isSelected ? const EdgeInsets.all(8.0) : const EdgeInsets.all(0),
                      child: Image.memory(
                        thumbnail,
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
                      color: themeState.isDarkMode
                          ? theme.appBarTheme.backgroundColor
                          : theme.textTheme.bodyLarge?.color)
                  : const Icon(Icons.radio_button_unchecked, color: Colors.white),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImagesWeb() async {
    try {
      final albumNotifier = ref.read(albumProvider.notifier);
      final imagesProvider = ref.read(imageSelectorProvider.notifier);
      
      final pickedFiles = await albumNotifier.pickImagesWeb();
      
      for (final file in pickedFiles) {
        // For web, we use the file name as the "asset ID"
        imagesProvider.toggleImage(file.name, file);
      }
      
      // Close the bottom sheet if it's open
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick images: $e')),
        );
      }
    }
  }

  // ... rest of your methods remain mostly the same, but update _uploadImages to handle web files properly

  Future<void> _uploadImages() async {
    final imagesProvider = ref.read(imageSelectorProvider.notifier);
    final imageSelectorState = ref.read(imageSelectorProvider);
    if (!mounted) return;

    setState(() {
      _loading = true;
      textFieldFocus.unfocus();
      textFieldFocus1.unfocus();
    });

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        _showSnackbar("User not authenticated");
        return;
      }

      // 1. First verify user exists (before starting uploads)
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (!userDoc.exists) {
        _showSnackbar("User not registered");
        return;
      }

      // 2. Upload all images first
      List<String> downloadUrls = [];
      for (XFile image in imageSelectorState.selectedImages) {
        Uint8List imageData;
        
        if (kIsWeb) {
          // On web, read the file as bytes directly
          imageData = await image.readAsBytes();
        } else {
          // On mobile, use file compression
          File file = File(image.path);
          imageData = (await FlutterImageCompress.compressWithFile(
            file.path,
            minWidth: 500,
            minHeight: 500,
            quality: 85,
          ))!;
        }

        String fileName = '${DateTime.now().millisecondsSinceEpoch}.${image.name.split('.').last}';
        TaskSnapshot uploadTask = await FirebaseStorage.instance
            .ref('images/posts/$fileName')
            .putData(imageData);
        String downloadUrl = await uploadTask.ref.getDownloadURL();
        downloadUrls.add(downloadUrl);
      }

      if (downloadUrls.isEmpty) {
        _showSnackbar("No images were uploaded");
        return;
      }

      // 3. Create post document
      final userData = userDoc.data() ?? {};
      final post = PostModel(
        id: uuid.v4(),
        userId: currentUser.uid,
        image: downloadUrls,
        caption: _captionController.text,
        location: _locationController.text,
        emojis: {},
        timestamp: DateTime.now(),
        totalReactions: 0,
        name: userData['name'] ?? '',
        handler: userData['handler'] ?? '',
        profilePicUrl: userData['profilePicUrl'] ?? '',
        bio: userData['bio'] ?? ''
      );

      // Add the post
      ref.read(postProvider.notifier).addPost(post);

      // Clear form and show success
      _captionController.clear();
      _locationController.clear();
      imagesProvider.resetSelection();
      
      if (!mounted) return;

      _showSnackbar(AppLocalizations.of(context)!.postAdded);
      if (!mounted) return;
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (ctx) => const Home()));
    } catch (e) {
      _showSnackbar(e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // ... rest of your existing methods remain unchanged
  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildTextField(TextEditingController controller, String labelText,
      ThemeState themeState, ThemeData theme,
      {bool isCaption = false}) {
    return TextField(
      controller: controller,
      focusNode: isCaption ? textFieldFocus1 : textFieldFocus,
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: TextStyle(
            color: themeState.isDarkMode
                ? theme.canvasColor
                : theme.appBarTheme.backgroundColor),
        border: OutlineInputBorder(
            borderSide: BorderSide(color: theme.cardColor),
            borderRadius: BorderRadius.circular(25)),
        filled: true,
        fillColor: themeState.isDarkMode
            ? Colors.white70
            : Theme.of(context).colorScheme.secondary.withAlpha(25),
      ),
      maxLines: isCaption ? 2 : 1,
    );
  }

  Widget _buildImageCarousel(
      ThemeState themeState,
      ImageSelectorState imageSelectorState,
      ImageSelectorNotifier imagesProvider,
      ThemeData theme) {
    return imageSelectorState.selectedImages.isEmpty
        ? Center(
            child: Text(
            AppLocalizations.of(context)!.noImagesSelected,
            style: TextStyle(
                color: themeState.isDarkMode
                    ? theme.canvasColor
                    : theme.appBarTheme.backgroundColor,
                fontSize: 18),
          ))
        : CarouselSlider(
            items: imageSelectorState.selectedImagesMap.map((entry) {
              String assetId = entry.keys.first;
              XFile image = entry[assetId]!;

              return Stack(
                alignment: Alignment.topRight,
                children: [
                  SizedBox(
                    height: 350,
                    width: double.infinity,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: kIsWeb 
                          ? Image.network(
                              image.path,
                              width: double.infinity,
                              fit: BoxFit.fitHeight,
                            )
                          : Image.file(
                              File(image.path),
                              width: double.infinity,
                              fit: BoxFit.fitHeight,
                            ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () =>
                        _removeImage(assetId, image, imagesProvider),
                  ),
                ],
              );
            }).toList(),
            options: CarouselOptions(
              height: 350,
              autoPlay: false,
              enableInfiniteScroll: false,
              enlargeCenterPage: true,
              viewportFraction: 1,
            ),
          );
  }

  void _removeImage(
      String assetId, XFile image, ImageSelectorNotifier imagesProvider) {
    imagesProvider.toggleImage(assetId, image);
  }

  @override
  Widget build(BuildContext context) {
    final imagesProvider = ref.read(imageSelectorProvider.notifier);
    final imageSelectorState = ref.watch(imageSelectorProvider);
    final localizations = AppLocalizations.of(context);
    final themeState = ref.watch(themeProvider);
    final theme = Theme.of(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: themeState.isDarkMode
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
                onPressed: _loading || imageSelectorState.selectedImages.isEmpty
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
                alignment: Alignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GestureDetector(
                        onTap: _loading ||
                                imageSelectorState.selectedImages.isNotEmpty
                            ? null
                            : _openImagePicker,
                        child: Container(
                          height: 350,
                          color: themeState.isDarkMode
                              ? Colors.white60
                              : theme.cardColor,
                          child: _buildImageCarousel(themeState,
                              imageSelectorState, imagesProvider, theme),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                          _locationController,
                          AppLocalizations.of(context)!.location,
                          themeState,
                          theme),
                      const SizedBox(height: 16),
                      _buildTextField(
                          _captionController,
                          AppLocalizations.of(context)!.caption,
                          themeState,
                          theme,
                          isCaption: true),
                    ],
                  ),
                  _loading
                      ? SizedBox(
                          width: double.infinity,
                          height: MediaQuery.of(context).size.height,
                          child: const LoadingIndicator())
                      : const SizedBox(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// import 'dart:io';
// import 'package:back_in_249/providers/album_provider.dart';
// import 'package:back_in_249/widgets/loading.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import '../l10n/app_localizations.dart';
// import 'package:flutter_image_compress/flutter_image_compress.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:photo_manager/photo_manager.dart';
// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:uuid/uuid.dart';
// import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

// import 'home.dart';
// import '../providers/image_selection_provider.dart';
// import '../models/post.dart';
// import '../providers/post_provider.dart';
// import '../providers/theme_provider.dart';

// class AddPostPage extends ConsumerStatefulWidget {
//   const AddPostPage({super.key});

//   @override
//   ConsumerState<AddPostPage> createState() => _PostState();
// }

// class _PostState extends ConsumerState<AddPostPage> {
//   final Uuid uuid = const Uuid();
//   final TextEditingController _captionController = TextEditingController();
//   final TextEditingController _locationController = TextEditingController();
//   final ItemScrollController _albumScrollController = ItemScrollController();
//   final ItemPositionsListener _albumPositionsListener =
//       ItemPositionsListener.create();

//   bool _loading = false;
//   final Map<String, Uint8List> _thumbnailCache = {};
//   FocusNode textFieldFocus = FocusNode();
//   FocusNode textFieldFocus1 = FocusNode();

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       ref.read(albumProvider.notifier).requestPermission();
//     });
//   }

//   Future<void> _openImagePicker() async {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (context) {
//         return Consumer(
//           builder: (context, ref, child) {
//             final imageSelectorState = ref.watch(imageSelectorProvider);
//             final imagesProvider = ref.read(imageSelectorProvider.notifier);
//             final albumState = ref.watch(albumProvider);
//             final albumNotifier = ref.read(albumProvider.notifier);

//             final themeState = ref.watch(themeProvider);
//             final theme = Theme.of(context);
//             final localizations = AppLocalizations.of(context);

//             // Sort albums to put Camera folder first
//             List<AssetPathEntity> sortedAlbums = [...albumState.albums];
//             sortedAlbums.sort((a, b) {
//               if (a.name.toLowerCase().contains('camera')) return -1;
//               if (b.name.toLowerCase().contains('camera')) return 1;
//               return 0;
//             });

//             return SizedBox(
//               height: MediaQuery.of(context).size.height * 0.8,
//               child: albumState.isAuth
//                   ? Column(
//                       children: [
//                         // Horizontal scrollable album list
//                         SizedBox(
//                           height: 65,
//                           child: ScrollablePositionedList.builder(
//                             itemScrollController: _albumScrollController,
//                             itemPositionsListener: _albumPositionsListener,
//                             scrollDirection: Axis.horizontal,
//                             itemCount: sortedAlbums.length,
//                             itemBuilder: (context, index) {
//                               final album = sortedAlbums[index];
//                               bool isSelected =
//                                   album == albumState.selectedAlbum;
//                               return Padding(
//                                 padding:
//                                     const EdgeInsets.symmetric(horizontal: 8.0),
//                                 child: ChoiceChip(
//                                   label: Text(album.name),
//                                   selected: isSelected,
//                                   onSelected: (selected) async {
//                                     if (selected && mounted) {
//                                       await albumNotifier.selectAlbum(album);
//                                       // setState(() {});
//                                     }
//                                   },
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                         Expanded(
//                           child: Stack(
//                             alignment: Alignment.topRight,
//                             children: [
//                               GridView.builder(
//                                 gridDelegate:
//                                     const SliverGridDelegateWithFixedCrossAxisCount(
//                                   crossAxisCount: 3,
//                                   childAspectRatio: 1,
//                                   mainAxisSpacing: 4,
//                                   crossAxisSpacing: 4,
//                                 ),
//                                 itemCount: albumState.assets.length,
//                                 itemBuilder: (context, index) {
//                                   if (index >= albumState.assets.length) {
//                                     return Container();
//                                   }
//                                   final asset = albumState.assets[index];
//                                   bool isSelected = imageSelectorState
//                                       .isImageSelected(asset.id);
//                                   bool isDisabled =
//                                       imageSelectorState.isMaxImagesReached();

//                                   return GestureDetector(
//                                     onTap: isDisabled
//                                         ? null
//                                         : () async {
//                                             var file = await asset.file;
//                                             if (file != null) {
//                                               imagesProvider.toggleImage(
//                                                   asset.id, XFile(file.path));
//                                             }
//                                           },
//                                     child: Stack(
//                                       alignment: Alignment.topLeft,
//                                       children: [
//                                         // Use thumbnail instead of full image
//                                         FutureBuilder<Uint8List?>(
//                                           future: _thumbnailCache[asset.id] !=
//                                                   null
//                                               ? Future.value(
//                                                   _thumbnailCache[asset.id])
//                                               : asset
//                                                   .thumbnailDataWithSize(
//                                                       const ThumbnailSize(
//                                                           200, 200))
//                                                   .then((data) {
//                                                   if (data != null) {
//                                                     _thumbnailCache[asset.id] =
//                                                         data;
//                                                   }
//                                                   return data;
//                                                 }),
//                                           builder: (context, snapshot) {
//                                             if (snapshot.hasError ||
//                                                 snapshot.data == null) {
//                                               return Container(
//                                                   color: Colors.grey);
//                                             }
//                                             final thumbnail = snapshot.data!;

//                                             return Opacity(
//                                               opacity: isDisabled ? 0.5 : 1.0,
//                                               child: Padding(
//                                                 padding: isSelected
//                                                     ? const EdgeInsets.all(8.0)
//                                                     : const EdgeInsets.all(0),
//                                                 child: Image.memory(
//                                                   thumbnail,
//                                                   fit: BoxFit.cover,
//                                                   width: double.infinity,
//                                                   height: double.infinity,
//                                                 ),
//                                               ),
//                                             );
//                                           },
//                                         ),
//                                         isSelected
//                                             ? Icon(Icons.check_circle,
//                                                 color: themeState.isDarkMode
//                                                     ? theme.appBarTheme
//                                                         .backgroundColor
//                                                     : theme.textTheme.bodyLarge
//                                                         ?.color)
//                                             : const Icon(
//                                                 Icons.radio_button_unchecked,
//                                                 color: Colors.white),
//                                       ],
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     )
//                   : SizedBox(
//                       width: double.infinity,
//                       child: Padding(
//                         padding: const EdgeInsets.all(8.0),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text(localizations!.albumPermissionDenied,
//                                 style: TextStyle(
//                                   color: themeState.isDarkMode
//                                       ? theme.canvasColor
//                                       : theme.appBarTheme.backgroundColor,
//                                   fontSize: 18,
//                                 )),
//                             IconButton(
//                                 onPressed: () {
//                                   ref
//                                       .read(albumProvider.notifier)
//                                       .requestPermission();
//                                 },
//                                 icon: Icon(Icons.filter))
//                           ],
//                         ),
//                       ),
//                     ),
//             );
//           },
//         );
//       },
//     );
//   }

//   // ... rest of your existing methods remain unchanged ...
//   Future<void> _uploadImages() async {
//     final imagesProvider = ref.read(imageSelectorProvider.notifier);
//     final imageSelectorState = ref.watch(imageSelectorProvider);
//     if (!mounted) return;

//     setState(() {
//       _loading = true;
//       textFieldFocus.unfocus();
//       textFieldFocus1.unfocus();
//     });

//     try {
//       final currentUser = FirebaseAuth.instance.currentUser;
//       if (currentUser == null) {
//         _showSnackbar("userNotAuthenticated");
//       }

//       // 1. First verify user exists (before starting uploads)
//       final userDoc = await FirebaseFirestore.instance
//           .collection('users')
//           .doc(currentUser!.uid)
//           .get();

//       if (!userDoc.exists) {
//         _showSnackbar("userNotRegistered");
//       }

//       // 2. Upload all images first
//       List<String> downloadUrls = [];
//       for (XFile image in imageSelectorState.selectedImages) {
//         File file = File(image.path);
//         var result = await FlutterImageCompress.compressWithFile(
//           file.path,
//           minWidth: 500,
//           minHeight: 500,
//           quality: 85,
//         );

//         String fileName =
//             '${DateTime.now().millisecondsSinceEpoch}.${image.name.split('.').last}';
//         TaskSnapshot uploadTask = await FirebaseStorage.instance
//             .ref('images/posts/$fileName')
//             .putData(result!);
//         String downloadUrl = await uploadTask.ref.getDownloadURL();
//         downloadUrls.add(downloadUrl);
//       }

//       if (downloadUrls.isEmpty) {
//         _showSnackbar("noImagesUploaded");
//       }

//       // 3. Create post document using transaction
//       await FirebaseFirestore.instance.runTransaction((transaction) async {
//         // Re-verify user exists as part of transaction
//         final freshUserDoc = await transaction.get(FirebaseFirestore.instance
//             .collection('users')
//             .doc(currentUser.uid));

//         if (!freshUserDoc.exists) {
//           _showSnackbar("userNotRegistered");
//         }

//         // Create post reference
//         final postRef =
//             FirebaseFirestore.instance.collection('posts').doc(uuid.v4());
//             // Get user info for name, handler, and profilePicUrl
//             final userData = freshUserDoc.data() ?? {};

//             // Create post data
//             final post = PostModel(
//               id: postRef.id,
//               userId: currentUser.uid,
//               image: downloadUrls,
//               caption: _captionController.text,
//               location: _locationController.text,
//               emojis: {},
//               timestamp: DateTime.now(),
//               totalReactions: 0,
//               name: userData['name'] ?? '',
//               handler: userData['handler'] ?? '',
//               profilePicUrl: userData['profilePicUrl'] ?? '',
//               bio: userData['bio']
//             );

//         // Set the post document
//         // transaction.set(postRef, post);
//         ref.read(postProvider.notifier).addPost(post);
//       });

//       // Clear form and show success
//       _captionController.clear();
//       _locationController.clear();
//       imagesProvider.resetSelection();
//       if (!mounted) return;

//       _showSnackbar(AppLocalizations.of(context)!.postAdded);
//       if (!mounted) return;
//       Navigator.of(context)
//           .pushReplacement(MaterialPageRoute(builder: (ctx) => const Home()));
//     } catch (e) {
//       _showSnackbar(e.toString());
//       // Optionally delete any uploaded images if post creation failed
//       // (Would require tracking which files were uploaded)
//     } finally {
//       if (mounted) {
//         setState(() => _loading = false);
//       }
//     }
//   }

//   void _showSnackbar(String message) {
//     ScaffoldMessenger.of(context)
//         .showSnackBar(SnackBar(content: Text(message)));
//   }

//   Widget _buildTextField(TextEditingController controller, String labelText,
//       ThemeState themeState, ThemeData theme,
//       {bool isCaption = false}) {
//     return TextField(
//       controller: controller,
//       focusNode: isCaption ? textFieldFocus1 : textFieldFocus,
//       decoration: InputDecoration(
//         labelText: labelText,
//         labelStyle: TextStyle(
//             color: themeState.isDarkMode
//                 ? theme.canvasColor
//                 : theme.appBarTheme.backgroundColor),
//         border: OutlineInputBorder(
//             borderSide: BorderSide(color: theme.cardColor),
//             borderRadius: BorderRadius.circular(25)),
//         filled: true,
//         fillColor: themeState.isDarkMode
//             ? Colors.white70
//             : Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
//       ),
//       maxLines: isCaption ? 2 : 1,
//     );
//   }

//   Widget _buildImageCarousel(
//       ThemeState themeState,
//       ImageSelectorState imageSelectorState,
//       ImageSelectorNotifier imagesProvider,
//       ThemeData theme) {
//     return imageSelectorState.selectedImages.isEmpty
//         ? Center(
//             child: Text(
//             AppLocalizations.of(context)!.noImagesSelected,
//             style: TextStyle(
//                 color: themeState.isDarkMode
//                     ? theme.canvasColor
//                     : theme.appBarTheme.backgroundColor,
//                 fontSize: 18),
//           ))
//         : CarouselSlider(
//             items: imageSelectorState.selectedImagesMap.map((entry) {
//               String assetId = entry.keys.first;
//               XFile image = entry[assetId]!;

//               return Stack(
//                 alignment: Alignment.topRight,
//                 children: [
//                   SizedBox(
//                     height: 350,
//                     width: double.infinity,
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(15),
//                       child: Image.file(
//                         File(image.path),
//                         width: double.infinity,
//                         fit: BoxFit.fitHeight,
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.close, color: Colors.red),
//                     onPressed: () =>
//                         _removeImage(assetId, image, imagesProvider),
//                   ),
//                 ],
//               );
//             }).toList(),
//             options: CarouselOptions(
//               height: 350,
//               autoPlay: false,
//               enableInfiniteScroll: false,
//               enlargeCenterPage: true,
//               viewportFraction: 1,
//             ),
//           );
//   }

//   void _removeImage(
//       String assetId, XFile image, ImageSelectorNotifier imagesProvider) {
//     imagesProvider.toggleImage(assetId, image);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final imagesProvider = ref.read(imageSelectorProvider.notifier);
//     final imageSelectorState = ref.watch(imageSelectorProvider);
//     final localizations = AppLocalizations.of(context);
//     final themeState = ref.watch(themeProvider);
//     final theme = Theme.of(context);
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: themeState.isDarkMode
//             ? theme.appBarTheme.backgroundColor
//             : theme.scaffoldBackgroundColor,
//         appBar: AppBar(
//           title: Text(localizations!.addPost),
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.photo_album),
//               onPressed: _loading ? null : _openImagePicker,
//             ),
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: ElevatedButton(
//                 onPressed: _loading || imageSelectorState.selectedImages.isEmpty
//                     ? null
//                     : _uploadImages,
//                 child: Text(localizations.postButton),
//               ),
//             ),
//           ],
//         ),
//         body: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: SingleChildScrollView(
//               child: Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       GestureDetector(
//                         onTap: _loading ||
//                                 imageSelectorState.selectedImages.isNotEmpty
//                             ? null
//                             : _openImagePicker,
//                         child: Container(
//                           height: 350,
//                           color: themeState.isDarkMode
//                               ? Colors.white60
//                               : theme.cardColor,
//                           child: _buildImageCarousel(themeState,
//                               imageSelectorState, imagesProvider, theme),
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       _buildTextField(
//                           _locationController,
//                           AppLocalizations.of(context)!.location,
//                           themeState,
//                           theme),
//                       const SizedBox(height: 16),
//                       _buildTextField(
//                           _captionController,
//                           AppLocalizations.of(context)!.caption,
//                           themeState,
//                           theme,
//                           isCaption: true),
//                     ],
//                   ),
//                   _loading
//                       ? SizedBox(
//                           width: double.infinity,
//                           height: MediaQuery.of(context).size.height,
//                           child: const LoadingIndicator())
//                       : const SizedBox(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
