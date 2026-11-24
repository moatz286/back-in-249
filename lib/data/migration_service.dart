import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FirestoreMigration {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Main migration function to clear reactions from all posts
  Future<MigrationResult> clearAllReactionsFromPosts({
    int batchSize = 100,
    bool dryRun = true, // Set to false to actually perform the migration
    ValueChanged<MigrationProgress>? onProgress,
  }) async {
    final result = MigrationResult();
    
    try {
      debugPrint('Starting reactions migration (dry run: $dryRun)...');
      
      // Get all posts
      final postsQuery = _firestore.collection('posts');
      final postsSnapshot = await postsQuery.get();
      
      if (postsSnapshot.docs.isEmpty) {
        debugPrint('No posts found to migrate');
        return result..success = true;
      }
      
      debugPrint('Found ${postsSnapshot.docs.length} posts to process');
      
      // Process posts in batches
      for (int i = 0; i < postsSnapshot.docs.length; i += batchSize) {
        final endIndex = (i + batchSize < postsSnapshot.docs.length) 
            ? i + batchSize 
            : postsSnapshot.docs.length;
        
        final batch = _firestore.batch();
        final batchPosts = postsSnapshot.docs.sublist(i, endIndex);
        
        for (final postDoc in batchPosts) {
          final postData = postDoc.data();
          
          // Check if this post has reactions to clear
          final hasReactions = postData.containsKey('emojis') || 
                              postData.containsKey('totalReactions');
          
          if (hasReactions) {
            result.postsWithReactions++;
            
            if (!dryRun) {
              // Prepare update data
              final updateData = <String, dynamic>{
                'emojis': {}, // Clear all emojis
                'totalReactions': 0, // Reset reaction count
              };
              
              // Add to batch
              batch.update(postDoc.reference, updateData);
            }
          } else {
            result.postsWithoutReactions++;
          }
          
          // Update progress
          if (onProgress != null) {
            onProgress(MigrationProgress(
              totalPosts: postsSnapshot.docs.length,
              processedPosts: i + batchPosts.length,
              postsWithReactions: result.postsWithReactions,
              postsWithoutReactions: result.postsWithoutReactions,
            ));
          }
        }
        
        // Commit batch if not in dry run mode
        if (!dryRun && batchPosts.isNotEmpty) {
          await batch.commit();
          result.batchesProcessed++;
          debugPrint('Committed batch ${result.batchesProcessed}');
        }
        
        // Small delay to avoid overwhelming Firestore
        await Future.delayed(const Duration(milliseconds: 100));
      }
      
      // Clear individual reaction documents if they exist in subcollection
      if (!dryRun) {
        await _clearReactionSubcollections(postsSnapshot.docs);
      }
      
      result.success = true;
      debugPrint('Migration completed successfully');
      
    } catch (e) {
      result.success = false;
      result.error = e.toString();
      debugPrint('Migration failed: $e');
    }
    
    return result;
  }

  // Clear reaction subcollections if they exist
  Future<void> _clearReactionSubcollections(List<QueryDocumentSnapshot<Map<String, dynamic>>> posts) async {
    debugPrint('Checking for reaction subcollections...');
    
    for (final postDoc in posts) {
      try {
        // Check if reactions subcollection exists
        final reactionsSnapshot = await postDoc.reference
            .collection('reactions')
            .limit(1)
            .get();
        
        if (reactionsSnapshot.docs.isNotEmpty) {
          debugPrint('Found reactions subcollection for post ${postDoc.id}');
          
          // Delete all reaction documents in the subcollection
          final batch = _firestore.batch();
          final allReactions = await postDoc.reference
              .collection('reactions')
              .get();
          
          for (final reactionDoc in allReactions.docs) {
            batch.delete(reactionDoc.reference);
          }
          
          await batch.commit();
          debugPrint('Cleared ${allReactions.docs.length} reactions from post ${postDoc.id}');
        }
      } catch (e) {
        debugPrint('Error processing reactions subcollection for post ${postDoc.id}: $e');
        // Continue with other posts even if one fails
      }
    }
  }

  // Alternative: Clear reactions from specific posts only
  Future<MigrationResult> clearReactionsFromSpecificPosts({
    required List<String> postIds,
    bool dryRun = true,
    ValueChanged<MigrationProgress>? onProgress,
  }) async {
    final result = MigrationResult();
    
    try {
      debugPrint('Clearing reactions from ${postIds.length} specific posts (dry run: $dryRun)...');
      
      for (int i = 0; i < postIds.length; i++) {
        final postId = postIds[i];
        
        try {
          final postDoc = await _firestore.collection('posts').doc(postId).get();
          
          if (postDoc.exists) {
            final postData = postDoc.data() as Map<String, dynamic>;
            final hasReactions = postData.containsKey('emojis') || 
                                postData.containsKey('totalReactions');
            
            if (hasReactions) {
              result.postsWithReactions++;
              
              if (!dryRun) {
                await postDoc.reference.update({
                  'emojis': {},
                  'totalReactions': 0,
                });
                
                // Also clear reactions subcollection if it exists
                await _clearReactionSubcollectionsForSinglePost(postDoc);
              }
            } else {
              result.postsWithoutReactions++;
            }
          } else {
            result.postsNotFound++;
          }
          
          // Update progress
          if (onProgress != null) {
            onProgress(MigrationProgress(
              totalPosts: postIds.length,
              processedPosts: i + 1,
              postsWithReactions: result.postsWithReactions,
              postsWithoutReactions: result.postsWithoutReactions,
              postsNotFound: result.postsNotFound,
            ));
          }
          
        } catch (e) {
          debugPrint('Error processing post $postId: $e');
          result.errors++;
        }
        
        // Small delay
        await Future.delayed(const Duration(milliseconds: 50));
      }
      
      result.success = true;
      debugPrint('Specific post migration completed');
      
    } catch (e) {
      result.success = false;
      result.error = e.toString();
      debugPrint('Specific post migration failed: $e');
    }
    
    return result;
  }

  // Helper method to clear reaction subcollections for a single DocumentSnapshot
  Future<void> _clearReactionSubcollectionsForSinglePost(DocumentSnapshot<Map<String, dynamic>> postDoc) async {
    try {
      // Check if reactions subcollection exists
      final reactionsSnapshot = await postDoc.reference
          .collection('reactions')
          .limit(1)
          .get();
      
      if (reactionsSnapshot.docs.isNotEmpty) {
        debugPrint('Found reactions subcollection for post ${postDoc.id}');
        
        // Delete all reaction documents in the subcollection
        final batch = _firestore.batch();
        final allReactions = await postDoc.reference
            .collection('reactions')
            .get();
        
        for (final reactionDoc in allReactions.docs) {
          batch.delete(reactionDoc.reference);
        }
        
        await batch.commit();
        debugPrint('Cleared ${allReactions.docs.length} reactions from post ${postDoc.id}');
      }
    } catch (e) {
      debugPrint('Error processing reactions subcollection for post ${postDoc.id}: $e');
    }
  }

  // Get statistics about posts with reactions
  Future<ReactionStatistics> getReactionStatistics() async {
    final statistics = ReactionStatistics();
    
    try {
      final postsSnapshot = await _firestore.collection('posts').get();
      
      for (final postDoc in postsSnapshot.docs) {
        final postData = postDoc.data();
        
        // Check for top-level reaction fields
        final hasEmojis = postData.containsKey('emojis');
        final hasTotalReactions = postData.containsKey('totalReactions');
        final totalReactions = postData['totalReactions'] ?? 0;
        
        if (hasEmojis || hasTotalReactions) {
          statistics.postsWithReactions++;
          statistics.totalReactions += totalReactions is int ? totalReactions : 0;
          
          // Count emojis if they exist
          if (hasEmojis && postData['emojis'] is Map) {
            final emojis = postData['emojis'] as Map;
            statistics.distinctEmojis.addAll(emojis.keys.map((e) => e.toString()));
          }
        } else {
          statistics.postsWithoutReactions++;
        }
        
        // Check for reactions subcollection
        try {
          final reactionsCount = await postDoc.reference
              .collection('reactions')
              .count()
              .get();
          
          statistics.postsWithSubcollections++;
          statistics.totalSubcollectionReactions += reactionsCount.count!;
        } catch (e) {
          // Subcollection doesn't exist or other error - that's fine
        }
      }
      
      statistics.success = true;
      
    } catch (e) {
      statistics.error = e.toString();
      debugPrint('Error getting reaction statistics: $e');
    }
    
    return statistics;
  }
}

// Data classes for migration results
class MigrationResult {
  bool success = false;
  String error = '';
  int batchesProcessed = 0;
  int postsWithReactions = 0;
  int postsWithoutReactions = 0;
  int postsNotFound = 0;
  int errors = 0;
}

class MigrationProgress {
  final int totalPosts;
  final int processedPosts;
  final int postsWithReactions;
  final int postsWithoutReactions;
  final int postsNotFound;
  
  MigrationProgress({
    required this.totalPosts,
    required this.processedPosts,
    this.postsWithReactions = 0,
    this.postsWithoutReactions = 0,
    this.postsNotFound = 0,
  });
  
  double get progress => processedPosts / totalPosts;
}

class ReactionStatistics {
  bool success = false;
  String error = '';
  int postsWithReactions = 0;
  int postsWithoutReactions = 0;
  int totalReactions = 0;
  int postsWithSubcollections = 0;
  int totalSubcollectionReactions = 0;
  Set<String> distinctEmojis = {};
}

// import 'package:cloud_firestore/cloud_firestore.dart';

// class PostMigrationService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // Main batch processing method
//   Future<void> processInBatches({
//     int batchSize = 50,
//     int delayMs = 1000,
//     bool deleteEmptyPosts = true,
//     bool migratePosts = true,
//   }) async {
//     try {
//       Query query = _firestore.collection('posts');
//       DocumentSnapshot? lastDocument;
//       int totalProcessed = 0;
//       int totalMigrated = 0;
//       int totalDeleted = 0;
//       int totalSkipped = 0;


//       while (true) {
//         // Get next batch
//         Query batchQuery = query.limit(batchSize);
//         if (lastDocument != null) {
//           batchQuery = batchQuery.startAfterDocument(lastDocument);
//         }

//         final QuerySnapshot snapshot = await batchQuery.get();
        
//         // Exit if no more documents
//         if (snapshot.docs.isEmpty) break;


//         // Process each document in the current batch
//         for (final DocumentSnapshot postDoc in snapshot.docs) {
//           final result = await processPost(
//             postDoc,
//             deleteEmptyPosts: deleteEmptyPosts,
//             migratePosts: migratePosts,
//           );
          
//           totalProcessed++;
//           switch (result) {
//             case PostProcessResult.migrated:
//               totalMigrated++;
//               break;
//             case PostProcessResult.deleted:
//               totalDeleted++;
//               break;
//             case PostProcessResult.skipped:
//               totalSkipped++;
//               break;
//           }
//         }

//         // Update last document for pagination
//         lastDocument = snapshot.docs.last;

//         // Print batch summary

//         // Delay before next batch (to avoid rate limiting)
//         if (delayMs > 0) {
//           await Future.delayed(Duration(milliseconds: delayMs));
//         }
//       }

//       // Final summary

//     } catch (e) {
//       rethrow;
//     }
//   }

//   // Updated processPost method with options
//   Future<PostProcessResult> processPost(
//     DocumentSnapshot postDoc, {
//     bool deleteEmptyPosts = true,
//     bool migratePosts = true,
//   }) async {
//     try {
//       final postData = postDoc.data() as Map<String, dynamic>?;
      
//       if (postData == null) {
//         return PostProcessResult.skipped;
//       }

//       // Check if post has 0 images and should be deleted
//       final images = List<String>.from(postData['image'] ?? []);
//       if (deleteEmptyPosts && images.isEmpty) {
//         await postDoc.reference.delete();
//         return PostProcessResult.deleted;
//       }

//       // Skip migration if disabled
//       if (!migratePosts) {
//         return PostProcessResult.skipped;
//       }

//       // Check if post already has the new fields
//       final hasNewFields = postData.containsKey('name') && 
//                           postData.containsKey('handler') &&
//                           postData.containsKey('profilePicUrl') &&
//                           postData.containsKey('bio');

//       if (hasNewFields) {
//         return PostProcessResult.skipped;
//       }

//       // Migrate post with user data
//       final String userId = postData['userId'] ?? '';
//       if (userId.isEmpty) {
//         return PostProcessResult.skipped;
//       }

//       final userDoc = await _firestore.collection('users').doc(userId).get();
      
//       if (userDoc.exists) {
//         final userData = userDoc.data() as Map<String, dynamic>;
        
//         await postDoc.reference.update({
//           'name': userData['name'] ?? '',
//           'handler': userData['handler'] ?? '',
//           'profilePicUrl': userData['profilePicUrl'] ?? '',
//           'bio': userData['bio'] ?? '',
//         });

//         return PostProcessResult.migrated;
//       } else {
//         // User not found, but we'll keep the post with empty values
//         await postDoc.reference.update({
//           'name': '',
//           'handler': '',
//           'profilePicUrl': '',
//           'bio': '',
//         });
        
//         return PostProcessResult.migrated;
//       }
//     } catch (e) {
//       return PostProcessResult.skipped;
//     }
//   }

//   // Convenience methods for specific operations
//   Future<void> migrateOnly({int batchSize = 50, int delayMs = 1000}) async {
//     await processInBatches(
//       batchSize: batchSize,
//       delayMs: delayMs,
//       deleteEmptyPosts: false,
//       migratePosts: true,
//     );
//   }

//   Future<void> deleteEmptyPostsOnly({int batchSize = 50, int delayMs = 1000}) async {
//     await processInBatches(
//       batchSize: batchSize,
//       delayMs: delayMs,
//       deleteEmptyPosts: true,
//       migratePosts: false,
//     );
//   }

//   Future<void> fullMigration({int batchSize = 50, int delayMs = 1000}) async {
//     await processInBatches(
//       batchSize: batchSize,
//       delayMs: delayMs,
//       deleteEmptyPosts: true,
//       migratePosts: true,
//     );
//   }

//   // Get user data for new posts (unchanged)
//   Future<Map<String, dynamic>> getUserDataForPost(String userId) async {
//     try {
//       final userDoc = await _firestore.collection('users').doc(userId).get();
      
//       if (userDoc.exists) {
//         final userData = userDoc.data() as Map<String, dynamic>;
//         return {
//           'name': userData['name'] ?? '',
//           'handler': userData['handler'] ?? '',
//           'profilePicUrl': userData['profilePicUrl'] ?? '',
//           'bio': userData['bio'] ?? '',
//         };
//       }
      
//       return {
//         'name': '',
//         'handler': '',
//         'profilePicUrl': '',
//         'bio': '',
//       };
//     } catch (e) {
//       return {
//         'name': '',
//         'handler': '',
//         'profilePicUrl': '',
//         'bio': '',
//       };
//     }
//   }
// }

// enum PostProcessResult {
//   migrated,
//   deleted,
//   skipped
// }