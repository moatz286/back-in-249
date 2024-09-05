// // import 'dart:io';

// // import 'package:flutter/material.dart';
// // import 'package:photo_manager/photo_manager.dart';
// // import 'package:firebase_core/firebase_core.dart';
// // import 'package:firebase_storage/firebase_storage.dart';

// // import 'preview.dart';

// // class PostPage extends StatefulWidget {
// //   const PostPage({super.key});

// //   @override
// //   State<PostPage> createState() => _PostPageState();
// // }

// // class _PostPageState extends State<PostPage> {
// //   late File _image;
// //   List<AssetEntity> _selectedAssets = [];
// //   final _formKey = GlobalKey<FormState>();
// //   final _captionController = TextEditingController();
// //   final _locationController = TextEditingController();

// //   late List<AssetPathEntity> _paths;

// //   late List<AssetEntity> _assets;

// //   Future<void> _loadAssets() async {
// //     final result = await PhotoManager.requestPermissionExtend();
// //     if (result.isAuth) {
// //       final paths = await PhotoManager.getAssetPathList();
// //       setState(() {
// //         _paths = paths;
// //       });
// //     }
// //   }

// //   Future<void> _loadAssetsThumbnail() async {
// //     for (var path in _paths) {
// //       final assets = await path.getAssetListPaged(page: 1, size: 3);
// //       setState(() {
// //         _assets = assets;
// //       });
// //     }
// //   }

// //   Future<void> _selectImage() async {
// //     if (_assets.isEmpty) {
// //       return;
// //     }
// //     final result = await Navigator.push(
// //       context,
// //       MaterialPageRoute(builder: (context) => AssetPreviewPage(_assets)),
// //     );
// //     if (result != null) {
// //       setState(() {
// //         _selectedAssets = result;
// //       });
// //     }
// //   }

// //   Future<void> _postImage() async {
// //     if (_formKey.currentState!.validate()) {
// //       _formKey.currentState!.save();
// //       if (_image. != null || _selectedAssets.isNotEmpty) {
// //         final storage = FirebaseStorage.instance;
// //         List<Future<String>> uploadTasks = [];
// //         if (_image != null) {
// //           final ref = storage.ref().child('images/${DateTime.now().millisecond.toString()}');
// //           final uploadTask = ref.putFile(_image);
// //           uploadTasks.add(uploadTask);
// //         }
// //         for (var asset in _selectedAssets) {
// //           final ref = storage.ref().child('images/${asset.title}');
// //           final uploadTask = ref.putFile(await asset.file);
// //           uploadTasks.add(uploadTask);
// //         }
// //         await Future.wait(uploadTasks);
// //         List<String> urls = [];
// //         for (var task in uploadTasks) {
// //           final snapshot = await task.whenComplete(() => {

// //           });
// //           final url = await snapshot.ref.getDownloadURL();
// //           urls.add(url);
// //         }
// //         if (_image != null) {
// //           setState(() {
// //             _image = null;
// //           });
// //         }
// //         for (var asset in _selectedAssets) {
// //           setState(() {
// //             _selectedAssets.remove(asset);
// //           });
// //         }
// //         if (urls.isNotEmpty) {
// //           showDialog(
// //             context: context,
// //             builder: (context) => AlertDialog(
// //               title: const Text('Image uploaded'),
// //               content: const Text('Image uploaded successfully'),
// //               actions: [
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(context),
// //                   child: const Text('OK'),
// //                 ),
// //               ],
// //             ),
// //           );
// //         }
// //       }
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text('Post'),
// //       ),
// //       body: Form(
// //         key: _formKey,
// //         child: Column(
// //           children: [
// //             const SizedBox(height: 16),
// //             (_image != null)
// //                 ? Image.file(_image ?? File(''))
// //                 : const Text('No image selected'),
// //             const SizedBox(height: 16),
// //             ElevatedButton(
// //               onPressed: () async {
// //                 await _loadAssets();
// //                 await _loadAssetsThumbnail();
// //               },
// //               child: const Text('Select Album'),
// //             ),
// //             const SizedBox(height: 16),
// //             ElevatedButton(
// //               onPressed: _selectImage,
// //               child: const Text('Select Images'),
// //             ),
// //             const SizedBox(height: 16),
// //             Row(
// //               children: [
// //                 const Text('Selected Images'),
// //                 const Spacer(),
// //                 ElevatedButton(
// //                   onPressed: () async {
// //                     setState(() {
// //                       _selectedAssets.clear();
// //                     });
// //                   },
// //                   child: const Text('Clear'),
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 16),
// //             GridView.count(
// //               crossAxisCount: 3,
// //               children: _selectedAssets.map((asset) {
// //                 return GestureDetector(
// //                   onTapUp: (details) async {
// //                     setState(() {
// //                       _selectedAssets.remove(asset);
// //                     });
// //                   },
// //                   child: Image.network(
// //                     asset.thumb.filePath ?? '',
// //                     fit: BoxFit.cover,
// //                   ),
// //                 );
// //               }).toList(),
// //             ),
// //             const SizedBox(height: 16),
// //             TextFormField(
// //               controller: _captionController,
// //               decoration: const InputDecoration(
// //                 labelText: 'Caption',
// //                 border: OutlineInputBorder(),
// //               ),
// //               validator: (value) {
// //                 if (value.isEmpty) {
// //                   return 'Please enter a caption';
// //                 }
// //                 return null;
// //               },
// //             ),
// //             const SizedBox(height: 16),
// //             TextFormField(
// //               controller: _locationController,
// //               decoration: const InputDecoration(
// //                 labelText: 'Location',
// //                 border: OutlineInputBorder(),
// //               ),
// //               validator: (value) {
// //                 if (value.isEmpty) {
// //                   return 'Please enter a location';
// //                 }
// //                 return null;
// //               },
// //             ),
// //             const SizedBox(height: 16),
// //             ElevatedButton(
// //               onPressed: _postImage,
// //               child: const Text('Post'),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:photo_manager/photo_manager.dart';
// import 'dart:io';

// class PostCreationScreen extends StatefulWidget {
//   const PostCreationScreen({super.key});

//   @override
//   PostCreationScreenState createState() => PostCreationScreenState();
// }

// class PostCreationScreenState extends State<PostCreationScreen> {
//   final _captionController = TextEditingController();
//   final _locationController = TextEditingController();
//   final List<File> _images = [];

//   Future<void> _pickImages() async {
//     final result = await PhotoManager.requestPermissionExtend();

//     if (result.isAuth) {
//       // Getting images from gallery
//       final List<AssetPathEntity> assets = await PhotoManager.getAssetPathList(
//           type: RequestType.image,
//           filterOption: FilterOptionGroup(
//             imageOption: const FilterOption(
//                 sizeConstraint: SizeConstraint(
//               maxWidth: 800,
//               maxHeight: 800,
//             )),
//           )
//           // type: AssetType.image,
//           // options:  FilterOptionGroup(
//           //   // set desired options for filtering
//           //   imageOption: FilterOption(sizeConstraint: const SizeConstraint(maxWidth: 800,
//           //   maxHeight: 800,)),

//           //   orders: [i],
//           // ),
//           );

//       // Converting Assets to Files
//       for (var asset in assets) {
//         final file = await asset.;
//         if (file != null) {
//           _images.add(file);
//         }
//       }
//       setState(() {});
//     } else {
//       // Handle permission denied
//       print("Permission denied");
//     }
//   }

//   Future<void> _uploadPost() async {
//     if (_images.isEmpty ||
//         _captionController.text.isEmpty ||
//         _locationController.text.isEmpty) {
//       // Show a message or handle validation
//       return;
//     }

//     List<String> imageUrls = [];

//     // Upload images to Firebase Storage
//     for (var image in _images) {
//       String imageUrl = await _uploadImageToFirebase(image);
//       imageUrls.add(imageUrl);
//     }

//     // Add post to Firestore
//     await FirebaseFirestore.instance.collection('posts').add({
//       'caption': _captionController.text,
//       'imageUrls': imageUrls, // Store multiple image URLs
//       'location': _locationController.text, // Use the location text field
//       'userId': FirebaseAuth.instance.currentUser?.uid,
//       'likes': [],
//     });

//     // Clear fields after submission
//     setState(() {
//       _images.clear();
//       _captionController.clear();
//       _locationController.clear();
//     });
//   }

//   Future<String> _uploadImageToFirebase(File image) async {
//     Reference ref = FirebaseStorage.instance.ref().child(
//         'posts/${DateTime.now().toString()}_${image.path.split('/').last}');
//     UploadTask uploadTask = ref.putFile(image);
//     await uploadTask;
//     return await ref.getDownloadURL();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Create Post"),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             TextField(
//               controller: _captionController,
//               decoration: const InputDecoration(labelText: 'Caption'),
//             ),
//             TextField(
//               controller: _locationController,
//               decoration: const InputDecoration(labelText: 'Location'),
//             ),
//             const SizedBox(height: 10),
//             _images.isEmpty
//                 ? const Text('No images selected.')
//                 : Wrap(
//                     spacing: 8.0,
//                     runSpacing: 8.0,
//                     children: _images.map((image) {
//                       return SizedBox(
//                         width: 100,
//                         height: 100,
//                         child: Image.file(image, fit: BoxFit.cover),
//                       );
//                     }).toList(),
//                   ),
//             ElevatedButton(
//               onPressed: _pickImages,
//               child: const Text('Pick Images'),
//             ),
//             const SizedBox(height: 10),
//             ElevatedButton(
//               onPressed: _uploadPost,
//               child: const Text('Submit Post'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
