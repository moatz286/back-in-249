// import 'dart:async';

import 'package:back_in_249/pages/profile.dart';
// import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// import '../models/user.dart';
import '../helpers/user_provider.dart';

// import 'package:your_app_name/user_provider.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Search"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: "Search for users",
                border: OutlineInputBorder(),
              ),
              autofocus: true,
              onChanged: (text) {
                // Search for users
                userProvider.searchUsers(text);
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: userProvider.searchResults.length,
                itemBuilder: (context, index) {
                  final user = userProvider.searchResults[index];
                  return ListTile(
                    title: Text(user.name,),
                    subtitle: Text(user.email),
                    onTap: () {
                      // Navigate to profile page
                      Navigator.of(context).push(
                        
                        MaterialPageRoute(builder: (context) => ProfilePage(userId: user.id,)),
                      );

                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// class SearchPage extends StatefulWidget {
//   const SearchPage({super.key});

//   @override
//   State<SearchPage> createState() => _SearchScreenState();
// }

// class _SearchScreenState extends State<SearchPage> {
//   final TextEditingController searchController = TextEditingController();
//   bool isShowUsers = false;
//   bool isLoading = true;

//   @override
//   Widget build(BuildContext context) {
//         final userProvider = Provider.of<UserProvider>(context);
//     return Scaffold(
//         appBar: AppBar(
//           backgroundColor: mobileBackgroundColor,
//           title: Form(
//             child: TextFormField(
//               controller: searchController,
//               decoration:
//                   const InputDecoration(labelText: 'Search for a user...'),
//               onFieldSubmitted: (String _) {
//                 setState(() {
//                   isShowUsers = true;
//                 });
//                 print(_);
//               },
//             ),
//           ),
//         ),
//         body: isShowUsers
//             ? FutureBuilder(
//                 future: FirebaseFirestore.instance
//                     .collection('users')
//                     .where(
//                       'name',
//                       isGreaterThanOrEqualTo: searchController.text,
//                     )
//                     .get(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) {
//                     return const Center(
//                       child: CircularProgressIndicator(),
//                     );
//                   }
//                   return ListView.builder(
//                     itemCount: (snapshot.data! as dynamic).docs.length,
//                     itemBuilder: (context, index) {
//                       return InkWell(
//                         onTap: () {
//                           Navigator.of(context).push(MaterialPageRoute(
//                             builder: (context) => ProfilePage(
//                                 userId: (snapshot.data! as dynamic).docs[index]
//                                     ['uid']),
//                           ));
//                         },
//                         child: ListTile(
//                           leading: CircleAvatar(
//                             backgroundImage: NetworkImage(
//                               (snapshot.data! as dynamic).docs[index]
//                                   ['photoURL'],
//                             ),
//                             radius: 16,
//                           ),
//                           title: Text(
//                             (snapshot.data! as dynamic).docs[index]['username'],
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               )
//             : FutureBuilder(
//                 future: FirebaseFirestore.instance.collection('posts').get(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) {
//                     const Center(
//                       child: CircularProgressIndicator(),
//                     );
//                   }


//                   return MasonryGridView.builder(
//                       crossAxisSpacing: 4,
//                       mainAxisSpacing: 4,
//                       gridDelegate:
//                           const SliverSimpleGridDelegateWithFixedCrossAxisCount(
//                               crossAxisCount: 2),
//                       itemCount: (snapshot.data! as dynamic).docs.length,
//                       itemBuilder: (context, index) {
//                         return ClipRRect(
//                           child: Image.network((snapshot.data! as dynamic)
//                               .docs[index]['postURL']),
//                         );
//                       });
//                 }
//                 )
//                 );
//   }
// }

// class SearchPage extends StatefulWidget {
//   const SearchPage({super.key});

//   @override
//   State<SearchPage> createState() => _SearchPageState();
// }

// class _SearchPageState extends State<SearchPage> {
//   final TextEditingController _searchController = TextEditingController();
//   List<UserModel> _searchResults = [];
//   Timer? _debounce;

//   void _onSearchChanged(String value) {
//     if (_debounce?.isActive ?? false) _debounce!.cancel();
//     _debounce = Timer(const Duration(milliseconds: 300), () {
//       _searchUsers(value);
//     });
//   }

//   void _searchUsers(String query) async {
//     if (query.isEmpty) {
//       setState(() {
//         _searchResults = [];
//       });
//       return;
//     }

//     // Perform Firestore query for users
//     final results = await FirebaseFirestore.instance
//         .collection('users')
//         .where('name', isGreaterThanOrEqualTo: query)
//         .where('name',
//             isLessThan: '$query\uf8ff') // To limit the result to suggestions
//         .get();

//     setState(() {
//       _searchResults = results.docs
//           .map((doc) => User.fromSnap(doc))
//           .toList();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Search Users'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             TextField(
//               controller: _searchController,
//               onChanged: _onSearchChanged,
//               keyboardType: TextInputType.name,
//               decoration: const InputDecoration(
//                 labelText: 'Search by Name or Handler',
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             const SizedBox(height: 16.0),
//             Expanded(
//               child: _searchResults.isEmpty
//                   ? const Center(child: Text('No results found'))
//                   : ListView.builder(
//                       itemCount: _searchResults.length,
//                       itemBuilder: (context, index) {
//                         final user = _searchResults[index];
//                         // final name = u
//                         return ListTile(
//                           title: Text(user.name),
//                           subtitle: Text("@${user.handler}"),
//                           leading: CircleAvatar(
//                             backgroundImage:
//                                 CachedNetworkImageProvider(user.profilePicUrl),
//                           ),
//                           onTap: () {
//                             // Handle user tap, e.g., navigate to user profile page
                            
//                             Navigator.of(context).push(
//                           MaterialPageRoute(
//                             builder: (context) =>  ProfilePage(userId: user.id,
                              
                              
//                             ),
//                           ),
//                         );
//                           },
//                         );
//                       },
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
