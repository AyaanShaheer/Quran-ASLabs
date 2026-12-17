import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// The app database. `main()` overrides this with a file-backed instance;
/// tests override with `AppDatabase.memory()`. UI code must depend on this
/// provider, never construct databases directly.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError(
    'databaseProvider must be overridden in main() or in tests',
  ),
);
