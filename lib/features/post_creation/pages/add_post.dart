import 'dart:io';
import 'package:latlong2/latlong.dart';
import 'package:back_in_249/features/post_creation/pages/location_picker_page.dart';
import 'package:back_in_249/features/post_creation/widgets/gallery_picker_sheet.dart';
import 'package:back_in_249/features/post_creation/widgets/photo_review.dart';
import 'package:back_in_249/features/post_creation/providers/album_provider.dart';
import 'package:back_in_249/core/widgets/loading.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:back_in_249/core/localization/app_localizations.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:back_in_249/features/post_creation/services/photo_metadata.dart';

import 'package:back_in_249/core/navigation/home.dart';
import 'package:back_in_249/features/post_creation/providers/image_selection_provider.dart';
import 'package:back_in_249/models/post.dart';
import 'package:back_in_249/features/feed/providers/post_provider.dart';
import 'package:back_in_249/core/theme/theme_provider.dart';

class AddPostPage extends ConsumerStatefulWidget {
  const AddPostPage({super.key});

  @override
  ConsumerState<AddPostPage> createState() => _PostState();
}

class _PostState extends ConsumerState<AddPostPage> {
  final Uuid uuid = const Uuid();
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  LatLng? _pin;

  bool _loading = false;

  // Photo-derived autofill. The `_auto*` flags say a value came from the photo
  // (so a different photo may replace it); any manual edit clears them.
  DateTime? _takenAt;
  bool _autoPin = false;
  bool _autoLocText = false;
  bool _autoDate = false;
  bool _filledNote = false;
  bool _settingText = false;

  // Upload progress and results kept across retries.
  double _progress = 0;
  int _uploadIndex = 0;
  int _uploadTotal = 0;
  final Map<String, String> _uploaded = {};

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
    _locationController.addListener(() {
      if (!_settingText) _autoLocText = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!kIsWeb) {
        // Only request album permission on mobile
        ref.read(albumProvider.notifier).requestPermission();
      }
    });
  }

  /// Fills location, map pin and date from the selected photos' metadata
  /// without overwriting anything the user entered themselves.
  Future<void> _applyAutofill(ImageSelectorState sel) async {
    if (sel.selectedImages.isEmpty) {
      setState(() {
        if (_autoPin) _pin = null;
        if (_autoDate) _takenAt = null;
        if (_autoLocText) {
          _settingText = true;
          _locationController.clear();
          _settingText = false;
        }
        _autoPin = _autoDate = _autoLocText = _filledNote = false;
      });
      return;
    }

    var filled = false;
    // Photos carry the exact spot they were taken (often someone's home), so
    // the suggested pin is rounded to ~1 km. The user can still drag it.
    final rawLoc = sel.firstWithLocation?.location;
    final loc = rawLoc == null
        ? null
        : LatLng((rawLoc.latitude * 100).round() / 100,
            (rawLoc.longitude * 100).round() / 100);
    if (loc != null && (_pin == null || _autoPin)) {
      final changed = _pin != loc;
      setState(() {
        _pin = loc;
        _autoPin = true;
      });
      filled = true;
      if (changed && (_locationController.text.isEmpty || _autoLocText)) {
        final name = await reverseGeocodeName(loc);
        if (mounted &&
            name != null &&
            (_locationController.text.isEmpty || _autoLocText)) {
          _settingText = true;
          _locationController.text = name;
          _settingText = false;
          _autoLocText = true;
        }
      }
    }

    final date = sel.firstWithDate?.takenAt;
    if (date != null && (_takenAt == null || _autoDate)) {
      setState(() {
        _takenAt = date;
        _autoDate = true;
      });
      filled = true;
    }

    if (mounted && filled && !_filledNote) setState(() => _filledNote = true);
  }

  /// Puts the chosen place's name in the Location field, unless the author
  /// already typed something there themselves. A searched place brings its
  /// name; a hand-dropped pin is looked up.
  Future<void> _fillPlaceName(PickedPlace picked) async {
    bool free() => _locationController.text.trim().isEmpty || _autoLocText;
    if (!free()) return;
    final name = picked.name ?? await reverseGeocodeName(picked.point);
    if (!mounted || name == null || name.isEmpty || !free()) return;
    _settingText = true;
    _locationController.text = name;
    _settingText = false;
    _autoLocText = true;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _takenAt ?? now,
      firstDate: DateTime(1950),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _takenAt = picked;
        _autoDate = false;
      });
    }
  }

  Future<void> _openImagePicker() async {
    if (kIsWeb) {
      // Web implementation - use file picker directly
      await _pickImagesWeb();
      return;
    }

    // Mobile: paged gallery sheet (see gallery_picker_sheet.dart)
    await showGalleryPicker(context);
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
          SnackBar(
              content: Text(
                  '${AppLocalizations.of(context)!.failedToPickImages}: $e')),
        );
      }
    }
  }

  Future<void> _uploadImages() async {
    // Ignore repeat taps while an upload is already running -- each extra tap
    // used to upload the same images and create another copy of the post.
    if (_loading) return;
    final imagesProvider = ref.read(imageSelectorProvider.notifier);
    final imageSelectorState = ref.read(imageSelectorProvider);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _loading = true;
      textFieldFocus.unfocus();
      textFieldFocus1.unfocus();
    });

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        _showSnackbar(l10n.userNotAuthenticated);
        return;
      }

      // 1. First verify user exists (before starting uploads)
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (!userDoc.exists) {
        _showSnackbar(l10n.userNotRegistered);
        return;
      }

      // 2. Upload all images first (already-uploaded ones are reused on retry)
      List<String> downloadUrls = [];
      final images = imageSelectorState.selectedImages;
      _uploadTotal = images.length;
      for (var i = 0; i < images.length; i++) {
        final image = images[i];
        if (mounted) {
          setState(() {
            _uploadIndex = i + 1;
            _progress = i / images.length;
          });
        }

        final cached = _uploaded[image.path];
        if (cached != null) {
          downloadUrls.add(cached);
          continue;
        }

        Uint8List imageData;
        if (kIsWeb) {
          // On web, read the file as bytes directly
          imageData = await image.readAsBytes();
        } else {
          // Long edge up to ~2048px at JPEG quality 90 (was ~500px / 85,
          // which made posts look soft). Location EXIF is stripped on
          // purpose: the post stores the location the author chose.
          final original = await File(image.path).readAsBytes();
          imageData = await FlutterImageCompress.compressWithFile(
                image.path,
                minWidth: 2048,
                minHeight: 2048,
                quality: 90,
                format: CompressFormat.jpeg,
              ) ??
              original;
        }

        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        final task = FirebaseStorage.instance
            .ref('images/posts/${FirebaseAuth.instance.currentUser!.uid}/$fileName')
            .putData(imageData, SettableMetadata(contentType: 'image/jpeg'));
        final sub = task.snapshotEvents.listen((snap) {
          if (snap.totalBytes > 0 && mounted) {
            setState(() => _progress =
                (i + snap.bytesTransferred / snap.totalBytes) / images.length);
          }
        });
        TaskSnapshot uploadTask;
        try {
          uploadTask = await task;
        } finally {
          await sub.cancel();
        }
        String downloadUrl = await uploadTask.ref.getDownloadURL();
        _uploaded[image.path] = downloadUrl;
        downloadUrls.add(downloadUrl);
      }

      if (downloadUrls.isEmpty) {
        _showSnackbar(l10n.noImagesUploaded);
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
          latitude: _pin?.latitude,
          longitude: _pin?.longitude,
          takenAt: _takenAt,
          emojis: {},
          timestamp: DateTime.now(),
          totalReactions: 0,
          name: userData['name'] ?? '',
          handler: userData['handler'] ?? '',
          profilePicUrl: userData['profilePicUrl'] ?? '',
          bio: userData['bio'] ?? '');

      // Add the post, and only report success if it actually saved.
      final postNotifier = ref.read(postProvider.notifier);
      final added = await postNotifier.addPost(post);
      if (!added) {
        _showSnackbar(postNotifier.lastError);
        return;
      }

      // Clear form and show success
      _captionController.clear();
      _locationController.clear();
      _pin = null;
      _takenAt = null;
      _uploaded.clear();
      imagesProvider.resetSelection();

      if (!mounted) return;

      _showSnackbar(AppLocalizations.of(context)!.postAdded);
      if (!mounted) return;
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (ctx) => const Home()));
    } catch (e) {
      debugPrint('Post upload failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(l10n.uploadFailedRetry),
          duration: const Duration(seconds: 8),
          action: SnackBarAction(label: l10n.retry, onPressed: _uploadImages),
        ));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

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

              final all = imageSelectorState.selectedImages;
              final position =
                  all.indexWhere((x) => x.path == image.path).clamp(0, 999);
              return Stack(
                alignment: AlignmentDirectional.topEnd,
                children: [
                  SizedBox(
                    height: 350,
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: () => _reviewPhotos(position, imagesProvider),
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
                  ),
                  PositionedDirectional(
                    top: 4,
                    end: 4,
                    child: RemovePhotoButton(
                      onPressed: () =>
                          _removeImage(assetId, image, imagesProvider),
                    ),
                  ),
                  PositionedDirectional(
                    top: 12,
                    start: 12,
                    child: PhotoCounterChip(
                        index: position, total: all.length),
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

  /// Full-screen review of the picked photos (swipe, zoom, remove).
  void _reviewPhotos(int index, ImageSelectorNotifier imagesProvider) {
    // Read through the container (not `ref`) so removing a photo still works
    // if this page was rebuilt or replaced while the review is open.
    final container = ProviderScope.containerOf(context);
    final state = container.read(imageSelectorProvider);
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => PhotoReviewPage(
        images: state.selectedImages,
        initialIndex: index,
        onRemove: (i) {
          final notifier = container.read(imageSelectorProvider.notifier);
          final entry =
              container.read(imageSelectorProvider).selectedImagesMap.elementAt(i);
          final id = entry.keys.first;
          notifier.toggleImage(id, entry[id]!);
          return container.read(imageSelectorProvider).selectedImages;
        },
      ),
    ));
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
    ref.listen<ImageSelectorState>(
        imageSelectorProvider, (prev, next) => _applyAutofill(next));
    return SafeArea(
      child: Scaffold(
        backgroundColor: themeState.isDarkMode
            ? theme.appBarTheme.backgroundColor
            : theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(localizations!.addPost),
          actions: [
            IconButton(
              tooltip: AppLocalizations.of(context)!.a11yAddPhoto,
              icon: const Icon(Icons.add_photo_alternate_outlined),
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
                      if (imageSelectorState.selectedImages.isNotEmpty)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: _loading
                                ? null
                                : () => _reviewPhotos(0, imagesProvider),
                            icon: const Icon(Icons.fullscreen),
                            label: Text(
                                AppLocalizations.of(context)!.reviewPhotos),
                          ),
                        ),
                      const SizedBox(height: 8),
                      _buildTextField(
                          _locationController,
                          AppLocalizations.of(context)!.location,
                          themeState,
                          theme),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () async {
                                final picked = await Navigator.of(context)
                                    .push<PickedPlace>(MaterialPageRoute(
                                        builder: (_) =>
                                            LocationPickerPage(initial: _pin)));
                                if (picked != null && mounted) {
                                  setState(() {
                                    _pin = picked.point;
                                    _autoPin = false;
                                  });
                                  await _fillPlaceName(picked);
                                }
                              },
                              icon: const Icon(Icons.map_outlined),
                              label:
                                  Text(AppLocalizations.of(context)!.pickOnMap),
                            ),
                            if (_pin != null)
                              InputChip(
                                avatar: const Icon(Icons.location_pin,
                                    color: Colors.red, size: 18),
                                label: Text(
                                    AppLocalizations.of(context)!.pinnedOnMap),
                                onDeleted: () => setState(() {
                                  _pin = null;
                                  _autoPin = false;
                                }),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _pickDate,
                              icon: const Icon(Icons.event_outlined),
                              label: Text(_takenAt == null
                                  ? AppLocalizations.of(context)!.addPhotoDate
                                  : '${AppLocalizations.of(context)!.photoDate}: ${DateFormat.yMMMd().format(_takenAt!)}'),
                            ),
                            if (_takenAt != null)
                              IconButton(
                                tooltip: AppLocalizations.of(context)!.label_delete,
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () => setState(() {
                                  _takenAt = null;
                                  _autoDate = false;
                                }),
                              ),
                          ],
                        ),
                      ),
                      if (_filledNote)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              Icon(Icons.auto_awesome,
                                  size: 16, color: theme.colorScheme.primary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _autoPin
                                      ? AppLocalizations.of(context)!
                                          .locationApproximate
                                      : AppLocalizations.of(context)!
                                          .dateFilledFromPhoto,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.primary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      _buildTextField(
                          _captionController,
                          AppLocalizations.of(context)!.caption,
                          themeState,
                          theme,
                          isCaption: true),
                      // Same action as the app bar button, placed after the
                      // caption, location and date so it is the last step.
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _loading ||
                                imageSelectorState.selectedImages.isEmpty
                            ? null
                            : _uploadImages,
                        style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52)),
                        child: Text(localizations.postButton),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                  _loading
                      ? SizedBox(
                          width: double.infinity,
                          height: MediaQuery.of(context).size.height,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const LoadingIndicator(),
                              const SizedBox(height: 16),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 32),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_uploadTotal > 0)
                                      Text(
                                        AppLocalizations.of(context)!
                                            .uploadingProgress(
                                                _uploadIndex, _uploadTotal),
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    const SizedBox(height: 8),
                                    LinearProgressIndicator(
                                      value: _progress > 0 ? _progress : null,
                                      minHeight: 6,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ))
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
