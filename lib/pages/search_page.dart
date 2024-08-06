import 'dart:async';

import 'package:back_in_249/pages/profile.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/user.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<UserModel> _searchResults = [];
  Timer? _debounce;

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _searchUsers(value);
    });
  }

  void _searchUsers(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    // Perform Firestore query for users
    final results = await FirebaseFirestore.instance
        .collection('users')
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name',
            isLessThan: '$query\uf8ff') // To limit the result to suggestions
        .get();

    setState(() {
      _searchResults = results.docs
          .map((doc) => UserModel.fromFirestore(doc.data()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Users'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              keyboardType: TextInputType.name,
              decoration: const InputDecoration(
                labelText: 'Search by Name or Handler',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16.0),
            Expanded(
              child: _searchResults.isEmpty
                  ? const Center(child: Text('No results found'))
                  : ListView.builder(
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final user = _searchResults[index];
                        // final name = u
                        return ListTile(
                          title: Text(user.name),
                          subtitle: Text("@${user.handler}"),
                          leading: CircleAvatar(
                            backgroundImage:
                                CachedNetworkImageProvider(user.profilePicUrl),
                          ),
                          onTap: () {
                            // Handle user tap, e.g., navigate to user profile page
                            
                            Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) =>  ProfilePage(userId: user.id,
                              
                              
                            ),
                          ),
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
