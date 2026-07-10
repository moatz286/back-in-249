import 'package:flutter_riverpod/legacy.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

class AlbumState {
  final List<dynamic> albums; // Changed from AssetPathEntity
  final dynamic selectedAlbum; // Changed from AssetPathEntity?
  final List<dynamic> assets; // Changed from AssetEntity
  final bool isLoading;
  final bool isAuth;

  AlbumState({
    required this.albums,
    this.selectedAlbum,
    required this.assets,
    this.isLoading = false,
    this.isAuth = false,
  });

  AlbumState copyWith({
    List<dynamic>? albums,
    dynamic selectedAlbum,
    List<dynamic>? assets,
    bool? isLoading,
    bool? isAuth,
  }) {
    return AlbumState(
      albums: albums ?? this.albums,
      selectedAlbum: selectedAlbum ?? this.selectedAlbum,
      assets: assets ?? this.assets,
      isLoading: isLoading ?? this.isLoading,
      isAuth: isAuth ?? this.isAuth,
    );
  }
}

class AlbumNotifier extends StateNotifier<AlbumState> {
  final ImagePicker _imagePicker = ImagePicker();
  
  AlbumNotifier()
      : super(AlbumState(
          albums: [],
          selectedAlbum: null,
          assets: [],
          isLoading: false,
        ));

  Future<void> requestPermission() async {
    if (kIsWeb) {
      // On web, we don't need album permissions, just use image picker directly
      state = state.copyWith(isAuth: true);
      return;
    }
    
    // Mobile implementation
    final result = await PhotoManager.requestPermissionExtend();
    state = state.copyWith(isAuth: result.isAuth);
    if (!result.isAuth) {
      throw Exception('Permission denied');
    }
    await fetchAlbums();
  }

  Future<void> fetchAlbums() async {
    if (kIsWeb) {
      // On web, we don't have albums concept, just set empty
      state = state.copyWith(
        albums: [],
        selectedAlbum: null,
        isLoading: false,
      );
      return;
    }
    
    // Mobile implementation
    state = state.copyWith(isLoading: true);
    try {
      final albums = await PhotoManager.getAssetPathList(type: RequestType.image);
      if (albums.isNotEmpty) {
        state = state.copyWith(
          albums: albums,
          selectedAlbum: albums.first,
          isLoading: false,
        );
        await fetchAssets();
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (error) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> fetchAssets() async {
    if (kIsWeb) {
      // On web, we don't fetch assets from albums
      state = state.copyWith(assets: [], isLoading: false);
      return;
    }
    
    if (state.selectedAlbum == null) return;

    state = state.copyWith(isLoading: true);
    try {
      final assets = await state.selectedAlbum!.getAssetListRange(start: 0, end: 1000);
      state = state.copyWith(
        assets: assets,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  // New method for web image picking
  Future<List<XFile>> pickImagesWeb() async {
    try {
      final List<XFile> pickedFiles = await _imagePicker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      return pickedFiles;
    } catch (e) {
      throw Exception('Failed to pick images: $e');
    }
  }

  Future<void> selectAlbum(dynamic album) async {
    if (kIsWeb) {
      // No album selection on web
      return;
    }
    state = state.copyWith(selectedAlbum: album, isLoading: true);
    await fetchAssets();
  }
}

final albumProvider = StateNotifierProvider<AlbumNotifier, AlbumState>((ref) {
  return AlbumNotifier();
});

// import 'package:flutter_riverpod/legacy.dart';
// import 'package:photo_manager/photo_manager.dart';

// class AlbumState {
//   final List<AssetPathEntity> albums;
//   final AssetPathEntity? selectedAlbum;
//   final List<AssetEntity> assets;
//   final bool isLoading;
//   final bool isAuth;

//   AlbumState({
//     required this.albums,
//     this.selectedAlbum,
//     required this.assets,
//     this.isLoading = false,
//     this.isAuth = false,
//   });

//   AlbumState copyWith({
//     List<AssetPathEntity>? albums,
//     AssetPathEntity? selectedAlbum,
//     List<AssetEntity>? assets,
//     bool? isLoading,
//     bool? isAuth,
//   }) {
//     return AlbumState(
//       albums: albums ?? this.albums,
//       selectedAlbum: selectedAlbum ?? this.selectedAlbum,
//       assets: assets ?? this.assets,
//       isLoading: isLoading ?? this.isLoading,
//       isAuth: isAuth ?? this.isAuth,
//     );
//   }
// }

// class AlbumNotifier extends StateNotifier<AlbumState> {
//   AlbumNotifier()
//       : super(AlbumState(
//           albums: [],
//           selectedAlbum: null,
//           assets: [],
//           isLoading: false,
//         ));

//   Future<void> requestPermission() async {
//     final result = await PhotoManager.requestPermissionExtend();
//     state = state.copyWith(isAuth: result.isAuth);
//     if (!result.isAuth) {
//       throw Exception('Permission denied');
//     }
//     await fetchAlbums();
//   }

//   Future<void> fetchAlbums() async {
//     state = state.copyWith(isLoading: true);
//     try {
//       final albums = await PhotoManager.getAssetPathList(type: RequestType.image);
//       if (albums.isNotEmpty) {
//         state = state.copyWith(
//           albums: albums,
//           selectedAlbum: albums.first,
//           isLoading: false,
//         );
//         await fetchAssets();
//       }
//     } catch (error) {
//       state = state.copyWith(isLoading: false);
//       rethrow;
//     }
//   }

//   Future<void> fetchAssets() async {
//     if (state.selectedAlbum == null) return;

//     state = state.copyWith(isLoading: true);
//     try {
//       final assets = await state.selectedAlbum!.getAssetListRange(start: 0, end: 1000);
//       state = state.copyWith(
//         assets: assets,
//         isLoading: false,
//       );
//     } catch (error) {
//       state = state.copyWith(isLoading: false);
//       rethrow;
//     }
//   }

//   Future<void> selectAlbum(AssetPathEntity album) async {
//     state = state.copyWith(selectedAlbum: album, isLoading: true);
//     await fetchAssets();
//   }
// }

// final albumProvider = StateNotifierProvider<AlbumNotifier, AlbumState>((ref) {
//   return AlbumNotifier();
// });