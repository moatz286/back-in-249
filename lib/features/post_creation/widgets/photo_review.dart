import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:back_in_249/core/localization/app_localizations.dart';

/// Round "remove photo" button laid over a picture: a dark translucent disc
/// with a white icon, so it reads on light and dark photos alike. The tap
/// target is 48dp even though the disc is smaller.
class RemovePhotoButton extends StatelessWidget {
  final VoidCallback onPressed;
  const RemovePhotoButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.a11yRemovePhoto,
      child: InkResponse(
        onTap: onPressed,
        radius: 24,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white70, width: 1.2),
              ),
              child: const Icon(Icons.close_rounded,
                  size: 20, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small "2 / 5" chip shown on the photo being reviewed.
class PhotoCounterChip extends StatelessWidget {
  final int index;
  final int total;
  const PhotoCounterChip({super.key, required this.index, required this.total});

  @override
  Widget build(BuildContext context) {
    if (total < 2) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text('${index + 1} / $total',
          style: const TextStyle(color: Colors.white, fontSize: 13)),
    );
  }
}

/// Full-screen review of the photos picked for a post: swipe between them,
/// remove one, then go back to finish the post.
class PhotoReviewPage extends StatefulWidget {
  final List<XFile> images;
  final int initialIndex;

  /// Called with the index to remove; returns the remaining images.
  final List<XFile> Function(int index) onRemove;

  const PhotoReviewPage({
    super.key,
    required this.images,
    required this.initialIndex,
    required this.onRemove,
  });

  @override
  State<PhotoReviewPage> createState() => _PhotoReviewPageState();
}

class _PhotoReviewPageState extends State<PhotoReviewPage> {
  late List<XFile> _images = List.of(widget.images);
  late int _index = widget.initialIndex.clamp(0, _images.length - 1);
  late final PageController _controller = PageController(initialPage: _index);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _remove() {
    final left = widget.onRemove(_index);
    if (left.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _images = List.of(left);
      _index = _index.clamp(0, _images.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(_images.isEmpty ? '' : '${_index + 1} / ${_images.length}'),
        actions: [
          IconButton(
            tooltip: l.a11yRemovePhoto,
            icon: const Icon(Icons.delete_outline),
            onPressed: _remove,
          ),
        ],
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: _images.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (context, i) {
          final path = _images[i].path;
          return Center(
            child: kIsWeb
                ? Image.network(path, fit: BoxFit.contain)
                : Image.file(File(path), fit: BoxFit.contain),
          );
        },
      ),
    );
  }
}
