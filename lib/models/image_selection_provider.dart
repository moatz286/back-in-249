import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class ImageSelectorModel with ChangeNotifier {
  // Change _selectedImages from List<XFile> to Set<String>
  final Set<Map<String, XFile>> _selectedImages = {}; // Store fileId with its corresponding XFile
  Set<Map<String, XFile>> get selectedImagesMap => _selectedImages;
  // Expose a method to get list of selected images
  List<XFile> get selectedImages => _selectedImages.map((entry) => entry.values.first).toList();

  // Method to toggle the selection state of an image
  void toggleImage(String assetEntityId, XFile image) {
    // Check if the image is already selected
    if (_selectedImages.any((entry) => entry.containsKey(assetEntityId))) {
      _selectedImages.removeWhere((entry) => entry.containsKey(assetEntityId));
    } else if (_selectedImages.length < 8) {
      // Add the image to the selected images set
      _selectedImages.add({assetEntityId: image});
    }
    // Notify listeners about state change
    notifyListeners();
  }

  // Check if an image is selected based on its assetEntityId
  bool isImageSelected(String assetEntityId) {
    return _selectedImages.any((entry) => entry.containsKey(assetEntityId));
  }

  // Check if the maximum number of images is reached
  bool isMaxImagesReached() {
    return _selectedImages.length >= 8;
  }
  void resetSelection() {
  _selectedImages.clear(); // Clear the selected images
  notifyListeners(); // Notify listeners to update the UI
}
}