import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

ImageProvider<Object>? profileImage(userDetails) {
    return userDetails?['profilePicUrl'] != ''
        ? CachedNetworkImageProvider(userDetails!['profilePicUrl'],)
        : null;
  }