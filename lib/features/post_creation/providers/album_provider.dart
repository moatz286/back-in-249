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
  final bool isLoadingMore;
  final bool hasMore;

  AlbumState({
    required this.albums,
    this.selectedAlbum,
    required this.assets,
    this.isLoading = false,
    this.isAuth = false,
    this.isLoadingMore = false,
    this.hasMore = true,
  });

  AlbumState copyWith({
    List<dynamic>? albums,
    dynamic selectedAlbum,
    List<dynamic>? assets,
    bool? isLoading,
    bool? isAuth,
    bool? isLoadingMore,
    bool? hasMore,
  }) {
    return AlbumState(
      albums: albums ?? this.albums,
      selectedAlbum: selectedAlbum ?? this.selectedAlbum,
      assets: assets ?? this.assets,
      isLoading: isLoading ?? this.isLoading,
      isAuth: isAuth ?? this.isAuth,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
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
    // mediaLocation: lets us read the GPS position stored in photos (Android 10+).
    final result = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        androidPermission:
            AndroidPermission(type: RequestType.image, mediaLocation: true),
      ),
    );
    state = state.copyWith(isAuth: result.isAuth);
    // Denied is a normal answer, not an error: isAuth=false already shows the
    // "allow access" prompt. Callers don't await this, so throwing here ended
    // up as an unhandled (fatal, on iOS) error.
    if (!result.isAuth) return;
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
      // An explicit newest-first order is required: without one, Android 10
      // devices build "ORDER BY LIMIT 60" and the query fails (empty picker).
      final albums = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        filterOption: FilterOptionGroup(
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );
      albums.sort((a, b) {
        int rank(AssetPathEntity e) => e.isAll
            ? 0
            : (e.name.toLowerCase().contains('camera') ? 1 : 2);
        return rank(a).compareTo(rank(b));
      });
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

  // Only a screenful or two of thumbnails is loaded up front; more arrive as
  // the user scrolls. (It used to fetch up to 1000 assets in one go.)
  static const int _pageSize = 60;
  int _page = 0;
  int _loadToken = 0; // drops results from an album the user already left

  Future<void> fetchAssets() async {
    if (kIsWeb) {
      // On web, we don't fetch assets from albums
      state = state.copyWith(assets: [], isLoading: false);
      return;
    }

    if (state.selectedAlbum == null) return;

    final token = ++_loadToken;
    _page = 0;
    state = state.copyWith(
        isLoading: true, assets: [], hasMore: true, isLoadingMore: false);
    try {
      final assets = await state.selectedAlbum!
          .getAssetListPaged(page: 0, size: _pageSize);
      if (token != _loadToken) return;
      state = state.copyWith(
        assets: assets,
        isLoading: false,
        hasMore: assets.length >= _pageSize,
      );
    } catch (error) {
      if (token == _loadToken) state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> loadMore() async {
    if (kIsWeb || state.selectedAlbum == null) return;
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    final token = _loadToken;
    state = state.copyWith(isLoadingMore: true);
    try {
      final next = await state.selectedAlbum!
          .getAssetListPaged(page: _page + 1, size: _pageSize);
      if (token != _loadToken) return;
      _page++;
      state = state.copyWith(
        assets: [...state.assets, ...next],
        isLoadingMore: false,
        hasMore: next.length >= _pageSize,
      );
    } catch (error) {
      if (token == _loadToken) state = state.copyWith(isLoadingMore: false);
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
    if (identical(album, state.selectedAlbum)) return;
    state = state.copyWith(selectedAlbum: album);
    await fetchAssets();
  }
}

final albumProvider = StateNotifierProvider<AlbumNotifier, AlbumState>((ref) {
  return AlbumNotifier();
});
