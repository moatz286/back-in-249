// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../providers/bookmark_provider.dart';

// class BookmarkButton extends ConsumerWidget {
//   final String userId;
//   final String postId;

//   const BookmarkButton({super.key, required this.userId, required this.postId});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final bookmarkState = ref.watch(bookmarkProvider);

//     return IconButton(
//       icon: Icon(
//         bookmarkState.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
//         color: bookmarkState.isBookmarked ? Colors.blue : Colors.grey,
//       ),
//       onPressed: () {
//         ref.read(bookmarkProvider.notifier).bookmarkPost(userId, postId);
//       },
//     );
//   }
// }