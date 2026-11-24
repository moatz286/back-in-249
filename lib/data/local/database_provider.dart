import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:back_in_249/data/local/database_helper.dart';

// Provider for DatabaseHelper singleton
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  // Access the singleton instance via the factory constructor
  // This is clean and ensures you get the one initialized instance.
  return DatabaseHelper(); 
});