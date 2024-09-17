import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../pages/profile.dart';

FutureBuilder<DocumentSnapshot<Map<String, dynamic>>> cardHeader(FirebaseFirestore firesStore,String postUid) {
    return FutureBuilder(
              future: firesStore
                  .collection('users')
                  .doc(postUid)
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  var userData =
                      snapshot.data!.data() as Map<String, dynamic>;
                  final userId = userData['id'];
                  final userName = userData['name'];
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16)
                        .copyWith(right: 0),
                    color: Colors.white,
                    //headerbar
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (context) =>
                                      ProfilePage(userId: userId))),
                          child: CircleAvatar(
                            radius: 25,
                            backgroundImage: userData['profilePicUrl'] == ''
                                ? null
                                : CachedNetworkImageProvider(
                                    userData['profilePicUrl'],
                                  ),
                            child: userData['profilePicUrl'] == ''
                                ? Text(
                                    userName
                                        .substring(0, 1)
                                        .toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userData['name'],
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ],
                            ),
                          ),
                        ),
                        postUid ==
                                FirebaseAuth.instance.currentUser?.uid
                            ? IconButton(
                                onPressed: () {
                                  showDialog(
                                      context: context,
                                      builder: (context) => Dialog(
                                            // backgroundColor: Colors.white10,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        16)),
                                            elevation: 0,
                                            child: ListView(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 16),
                                              shrinkWrap: true,
                                              children: ["Delete", "edit"]
                                                  .map((e) => InkWell(
                                                        onTap: () async {
                                                          // String res =
                                                          //     await FireStoreMethods()
                                                          //         .deletePost(
                                                          //             widget.snap['postId']);
                                                          // showSnackBar(res, context);
                                                          // Navigator.pop(context);
                                                        },
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical:
                                                                      12,
                                                                  horizontal:
                                                                      16),
                                                          child: Center(
                                                              child: Text(e)),
                                                        ),
                                                      ))
                                                  .toList(),
                                            ),
                                          ));
                                },
                                icon: const Icon(
                                  Icons.more_vert,
                                ))
                            : const SizedBox()
                      ],
                    ),
                  );
                }
                return const SizedBox();
              });
  }