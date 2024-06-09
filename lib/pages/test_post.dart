// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:photo_manager/photo_manager.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_storage/firebase_storage.dart';

// import 'preview.dart';

// class PostPage extends StatefulWidget {
//   const PostPage({super.key});

//   @override
//   State<PostPage> createState() => _PostPageState();
// }

// class _PostPageState extends State<PostPage> {
//   late File _image;
//   List<AssetEntity> _selectedAssets = [];
//   final _formKey = GlobalKey<FormState>();
//   final _captionController = TextEditingController();
//   final _locationController = TextEditingController();
  
//   late List<AssetPathEntity> _paths;
  
//   late List<AssetEntity> _assets;

//   Future<void> _loadAssets() async {
//     final result = await PhotoManager.requestPermissionExtend();
//     if (result.isAuth) {
//       final paths = await PhotoManager.getAssetPathList();
//       setState(() {
//         _paths = paths;
//       });
//     }
//   }

//   Future<void> _loadAssetsThumbnail() async {
//     for (var path in _paths) {
//       final assets = await path.getAssetListPaged(page: 1, size: 3);
//       setState(() {
//         _assets = assets;
//       });
//     }
//   }

//   Future<void> _selectImage() async {
//     if (_assets.isEmpty) {
//       return;
//     }
//     final result = await Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => AssetPreviewPage(_assets)),
//     );
//     if (result != null) {
//       setState(() {
//         _selectedAssets = result;
//       });
//     }
//   }

//   Future<void> _postImage() async {
//     if (_formKey.currentState!.validate()) {
//       _formKey.currentState!.save();
//       if (_image. != null || _selectedAssets.isNotEmpty) {
//         final storage = FirebaseStorage.instance;
//         List<Future<String>> uploadTasks = [];
//         if (_image != null) {
//           final ref = storage.ref().child('images/${DateTime.now().millisecond.toString()}');
//           final uploadTask = ref.putFile(_image);
//           uploadTasks.add(uploadTask);
//         }
//         for (var asset in _selectedAssets) {
//           final ref = storage.ref().child('images/${asset.title}');
//           final uploadTask = ref.putFile(await asset.file);
//           uploadTasks.add(uploadTask);
//         }
//         await Future.wait(uploadTasks);
//         List<String> urls = [];
//         for (var task in uploadTasks) {
//           final snapshot = await task.whenComplete(() => {
            
//           });
//           final url = await snapshot.ref.getDownloadURL();
//           urls.add(url);
//         }
//         if (_image != null) {
//           setState(() {
//             _image = null;
//           });
//         }
//         for (var asset in _selectedAssets) {
//           setState(() {
//             _selectedAssets.remove(asset);
//           });
//         }
//         if (urls.isNotEmpty) {
//           showDialog(
//             context: context,
//             builder: (context) => AlertDialog(
//               title: const Text('Image uploaded'),
//               content: const Text('Image uploaded successfully'),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text('OK'),
//                 ),
//               ],
//             ),
//           );
//         }
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Post'),
//       ),
//       body: Form(
//         key: _formKey,
//         child: Column(
//           children: [
//             const SizedBox(height: 16),
//             (_image != null)
//                 ? Image.file(_image ?? File(''))
//                 : const Text('No image selected'),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () async {
//                 await _loadAssets();
//                 await _loadAssetsThumbnail();
//               },
//               child: const Text('Select Album'),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: _selectImage,
//               child: const Text('Select Images'),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 const Text('Selected Images'),
//                 const Spacer(),
//                 ElevatedButton(
//                   onPressed: () async {
//                     setState(() {
//                       _selectedAssets.clear();
//                     });
//                   },
//                   child: const Text('Clear'),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             GridView.count(
//               crossAxisCount: 3,
//               children: _selectedAssets.map((asset) {
//                 return GestureDetector(
//                   onTapUp: (details) async {
//                     setState(() {
//                       _selectedAssets.remove(asset);
//                     });
//                   },
//                   child: Image.network(
//                     asset.thumb.filePath ?? '',
//                     fit: BoxFit.cover,
//                   ),
//                 );
//               }).toList(),
//             ),
//             const SizedBox(height: 16),
//             TextFormField(
//               controller: _captionController,
//               decoration: const InputDecoration(
//                 labelText: 'Caption',
//                 border: OutlineInputBorder(),
//               ),
//               validator: (value) {
//                 if (value.isEmpty) {
//                   return 'Please enter a caption';
//                 }
//                 return null;
//               },
//             ),
//             const SizedBox(height: 16),
//             TextFormField(
//               controller: _locationController,
//               decoration: const InputDecoration(
//                 labelText: 'Location',
//                 border: OutlineInputBorder(),
//               ),
//               validator: (value) {
//                 if (value.isEmpty) {
//                   return 'Please enter a location';
//                 }
//                 return null;
//               },
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: _postImage,
//               child: const Text('Post'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }