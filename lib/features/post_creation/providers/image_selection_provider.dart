import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';

import 'package:back_in_249/features/post_creation/services/photo_metadata.dart';

// Define the state for ImageSelectorModel
class ImageSelectorState {
  final Set<Map<String, XFile>> selectedImagesMap;

  /// Where/when each selected photo was taken (keyed like [selectedImagesMap]).
  final Map<String, PhotoMeta> meta;

  ImageSelectorState({required this.selectedImagesMap, this.meta = const {}});

  /// First selected photo that carries a GPS position, in selection order.
  PhotoMeta? get firstWithLocation {
    for (final e in selectedImagesMap) {
      final m = meta[e.keys.first];
      if (m?.location != null) return m;
    }
    return null;
  }

  /// First selected photo that carries a capture date, in selection order.
  PhotoMeta? get firstWithDate {
    for (final e in selectedImagesMap) {
      final m = meta[e.keys.first];
      if (m?.takenAt != null) return m;
    }
    return null;
  }

  // Expose a method to get list of selected images
  List<XFile> get selectedImages =>
      selectedImagesMap.map((entry) => entry.values.first).toList();

  // Check if an image is selected based on its assetEntityId
  bool isImageSelected(String assetEntityId) {
    return selectedImagesMap.any((entry) => entry.containsKey(assetEntityId));
  }

  // Check if the maximum number of images is reached
  bool isMaxImagesReached() {
    return selectedImagesMap.length >= 8;
  }
}

// Create a StateNotifier for ImageSelectorModel
class ImageSelectorNotifier extends StateNotifier<ImageSelectorState> {
  ImageSelectorNotifier()
      : super(ImageSelectorState(selectedImagesMap: {}));

  // Method to toggle the selection state of an image
  void toggleImage(String assetEntityId, XFile image, {PhotoMeta? meta}) {
    final selectedImagesMap = {...state.selectedImagesMap};
    final metaMap = {...state.meta};

    // Check if the image is already selected
    if (selectedImagesMap.any((entry) => entry.containsKey(assetEntityId))) {
      selectedImagesMap.removeWhere((entry) => entry.containsKey(assetEntityId));
      metaMap.remove(assetEntityId);
    } else if (selectedImagesMap.length < 8) {
      // Add the image to the selected images set
      selectedImagesMap.add({assetEntityId: image});
      if (meta != null) metaMap[assetEntityId] = meta;
    }

    // Update the state
    state = ImageSelectorState(selectedImagesMap: selectedImagesMap, meta: metaMap);
  }

  // Reset the selection
  void resetSelection() {
    state = ImageSelectorState(selectedImagesMap: {});
  }
}

// Create a Riverpod provider for ImageSelectorNotifier
final imageSelectorProvider =
    StateNotifierProvider<ImageSelectorNotifier, ImageSelectorState>((ref) {
  return ImageSelectorNotifier();
});