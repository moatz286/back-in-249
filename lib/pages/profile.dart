import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfileState();
}

class _ProfileState extends State<ProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  late String _username = '';
  late String _profilePicUrl = '';
  late List<String> _following = [];
  late List<String> _followers = [];
  late List<String> _posts = [];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final User? user = _auth.currentUser;
    if (user != null) {
      setState(()  {
        _username = user.displayName ?? '';
        // _profilePicUrl =  user.photoURL;
        _following = [];
        _followers = [];
        _posts = [];
      });
      _streamUserDetails();
    }
  }

  // Future<String> _getProfilePicUrl(String userId) async {
  //   final Reference storageRef = _storage.ref('profile_pics/$userId.jpg');
  //   final String url = await storageRef.getDownloadURL();
  //   return url;
  // }

  Future<void> _streamUserDetails() async {
    final FirebaseFirestore db = FirebaseFirestore.instance;
    final DocumentReference userRef = db.collection('users').doc(_auth.currentUser!.uid);
    final Stream<DocumentSnapshot> stream = userRef.snapshots();

    stream.listen((snapshot) {
      setState(() {
        if (snapshot.exists) {
          _username = snapshot.get('username');
          _profilePicUrl = snapshot.get('profilePicUrl');
          _following = snapshot.get('following');
          _followers = snapshot.get('followers');
          _posts = snapshot.get('posts');
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    var followers = _followers.length;
    var following = _following.length;
    var posts = _posts.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(_username),
      ),
      body: SizedBox(
        width: double.infinity,
        child: ListView(
          children: [
            // Profile picture and followers/following
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage(_profilePicUrl.isEmpty ? 'https://png.pngtree.com/png-clipart/20210915/ourmid/pngtree-user-avatar-placeholder-black-png-image_3918427.jpg' : _profilePicUrl),
                      ),
                      const SizedBox(width: 15),
                      Text('$followers followers'),
                      const SizedBox(width: 15),
                      Text('$following following'),
                      const SizedBox(width: 15),
                      Text('$posts posts'),
                    ],
                  ),
                ),
                        const SizedBox(height: 20),
                        // Posts
                        GridView.count(
            crossAxisCount: 3, // show 3 posts per row
            shrinkWrap: true,
            children: _posts.map((post) {
              return Image.network(post);
            }).toList(),
                        ),
              ],
            ),
          ],
        
        ),
      ),
    );
  }
}