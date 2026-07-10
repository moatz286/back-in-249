import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';

// Define the state for ImageSelectorModel
class ImageSelectorState {
  final Set<Map<String, XFile>> selectedImagesMap;

  ImageSelectorState({required this.selectedImagesMap});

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
  void toggleImage(String assetEntityId, XFile image) {
    final selectedImagesMap = {...state.selectedImagesMap};

    // Check if the image is already selected
    if (selectedImagesMap.any((entry) => entry.containsKey(assetEntityId))) {
      selectedImagesMap.removeWhere((entry) => entry.containsKey(assetEntityId));
    } else if (selectedImagesMap.length < 8) {
      // Add the image to the selected images set
      selectedImagesMap.add({assetEntityId: image});
    }

    // Update the state
    state = ImageSelectorState(selectedImagesMap: selectedImagesMap);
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