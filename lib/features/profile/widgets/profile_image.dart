import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

ImageProvider<Object>? profileImage(Map<String, dynamic> userDetails) {
    if (userDetails['profilePicUrl'] != null && userDetails['profilePicUrl'].isNotEmpty) {
    return CachedNetworkImageProvider(userDetails['profilePicUrl']);
  } else {
    return AssetImage("assets/images/user-placeholder.png");
  }
  }