import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class ImagePreloader {
  static Future<void> preloadImages(List<String> imageUrls) async {
    final List<Future<void>> preloadFutures = [];
    
    for (final url in imageUrls) {
      preloadFutures.add(
        precacheImage(
          CachedNetworkImageProvider(url),
          // Use a dummy context or get it from navigator
          RootKey.navigatorKey.currentContext!,),
      );
    }
    
    await Future.wait(preloadFutures);
  }
}

// Create a navigator key for global access
class RootKey {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
}