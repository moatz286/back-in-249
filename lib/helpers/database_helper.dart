import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/post.dart';
import '../models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'posts.db');
    return await openDatabase(
      path,
      version: 2, // Increment this version number if you've previously set it to 1
      onCreate: (db, version) async {
        // Create the posts table
        await db.execute('''
          CREATE TABLE posts (
            id TEXT PRIMARY KEY,
            userId TEXT,
            timestamp TEXT,
            image TEXT,
            location TEXT,
            caption TEXT,
            emojis TEXT,
            totalReactions INTEGER
          )
        ''');
// Create the users table
await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        isPrivate BOOLEAN,
        email TEXT,
        name TEXT,
        handler TEXT,
        bio TEXT,
        profilePicUrl TEXT,
        password TEXT,
        bookmarks TEXT, -- You can decide to JSON encode this
        posts TEXT,     -- You can decide to JSON encode this
        followers TEXT, -- You can decide to JSON encode this
        following TEXT  -- You can decide to JSON encode this
      )
    ''');
        // Create the reactions table
        await db.execute('''
          CREATE TABLE reactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            postId TEXT,
            userId TEXT,
            emoji TEXT,
            UNIQUE(postId, userId)
          )
        ''');

        // Create bookmarks table if you also need it
        await db.execute('''
          CREATE TABLE bookmarks (
            userId TEXT,
            postId TEXT,
            PRIMARY KEY (userId, postId)
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Create the reactions table if it was not created in the previous version
          await db.execute('''
            CREATE TABLE reactions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              postId TEXT,
              userId TEXT,
              emoji TEXT,
              UNIQUE(postId, userId)
            )
          ''');
        }
        // Add further upgrades as necessary for future versions
      },
    );
  }
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }
  // Post
  Future<void> createPost(PostModel post) async {
    final id = jsonEncode(post.id);
    final caption = jsonEncode(post.caption);
    final emojis = jsonEncode(post.emojis);
    final images = jsonEncode(post.image);
    final location = jsonEncode(post.location);
    final timeStamp = jsonEncode(post.timestamp);
    final totalReactions = jsonEncode(post.totalReactions);
    final userId = jsonEncode(post.userId);
    
    final db = await database; 
    await db.insert('posts', {'id': id, 'caption': caption, 'emojis': emojis, 'image': images, 'location': location, 'timestamp': timeStamp, 'totalReactions': totalReactions, 'userId':userId});
  }

  Future<List<PostModel>> readPosts() async {
    final db = await database; 
    final List<Map<String, dynamic>> maps = await db.query('posts');

    return List.generate(maps.length, (i) {
      return PostModel(
        id: maps[i]['id'],
        userId: maps[i]['userId'],
        timestamp: maps[i]['timestamp'],
        image: List<String>.from(maps[i]['image']),
        location: maps[i]['location'],
        caption: maps[i]['caption'],
        emojis: maps[i]['emojis'] != null ? Map.from(maps[i]['emojis']) : {},
        totalReactions: maps[i]['totalReactions'],
      );
    });
  }

  Future<void> updatePost(PostModel post) async {
    final db = await database; 
    await db.update(
      'posts', 
      post.toJson(), 
      where: 'id = ?', 
      whereArgs: [post.id],
    );
  }

  Future<void> deletePost(PostModel post) async {
    final db = await database; 
    await db.delete(
      'posts', 
      where: 'id = ?', 
      whereArgs: [post.id],
    );
  }

  Future<void> insertPosts(List<PostModel> posts) async {
    final db = await database;
    await db.transaction((txn) async {
      for (var post in posts) {
        int timestampInSeconds = post.timestamp.seconds; // or however you're getting the timestamp
        String images = jsonEncode(post.image);
        String emojis = jsonEncode(post.emojis);
        await txn.insert('posts', {'id': post.id, 'caption': post.caption, 'emojis': emojis, 'images':images, 'location':post.location, 'timestamp': timestampInSeconds, 'totalReactions': post.totalReactions},
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

   // Bookmark Methods
  Future<void> addBookmark(String userId, String postId) async {
    final db = await database;
    await db.insert('bookmarks', {'userId': userId, 'postId': postId}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeBookmark(String userId, String postId) async {
    final db = await database;
    await db.delete('bookmarks', where: 'userId = ? AND postId = ?', whereArgs: [userId, postId]);
  }

  Future<List<String>> getBookmarks(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('bookmarks', where: 'userId = ?', whereArgs: [userId]);
    return List.generate(maps.length, (i) => maps[i]['postId'] as String);
  }

  // Reaction Methods
  Future<void> addReaction(String postId, String userId, String emoji) async {
    final db = await database;
    await db.insert('reactions', {'postId': postId, 'userId': userId, 'emoji': emoji}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeReaction(String postId, String userId) async {
    final db = await database;
    await db.delete('reactions', where: 'postId = ? AND userId = ?', whereArgs: [postId, userId]);
  }

  Future<Map<String, List<String>>> getReactions(String postId) async {
  final db = await database;  // Make sure the database is opened
  // Query the reactions table for the given postId
  final List<Map<String, dynamic>> maps = await db.query(
    'reactions',
    where: 'postId = ?',
    whereArgs: [postId],
  );

  // Initialize a map to store the reactions
  final Map<String, List<String>> reactions = {};

  // Process each row from the query results
  for (var row in maps) {
    final String emoji = row['emoji'];
    final String userId = row['userId'];

    // If the emoji key does not yet exist in the reactions map, initialize it
    if (!reactions.containsKey(emoji)) {
      reactions[emoji] = [];  // Create a new list for this emoji
    }

    // Add the userId to the corresponding emoji list
    reactions[emoji]!.add(userId);
  }

  // Return the map of reactions
  return reactions;
}

  // User
  Future<void> createUser(UserModel user) async {
  final db = await database; 
  await db.insert('users', user.toMap());
}

Future<UserModel?> readUser(String userId) async {
  final db = await database; 
  final List<Map<String, dynamic>> maps = await db.query(
    'users',
    where: 'id = ?',
    whereArgs: [userId],
  );

  if (maps.isNotEmpty) {
    return UserModel.fromMap(maps.first);
  }
  return null; // User not found
}

Future<void> updateUser(UserModel user) async {
  final db = await database; 
  await db.update(
    'users', 
    user.toMap(), 
    where: 'id = ?', 
    whereArgs: [user.id],
  );
}

Future<void> deleteUser(String userId) async {
  final db = await database; 
  await db.delete(
    'users', 
    where: 'id = ?', 
    whereArgs: [userId],
  );
}
}