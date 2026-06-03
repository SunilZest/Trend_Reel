import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

/// Utilities to clear local app storage and caches.
class LocalStorageService {
  /// Clear all SharedPreferences keys.
  Future<void> clearSharedPreferences() async {
    final sp = await SharedPreferences.getInstance();
    await sp.clear();
  }

  /// Delete all files inside the default sqlite databases directory.
  /// This removes any local sqlite DBs created via `sqflite`.
  Future<void> deleteSqliteDatabases() async {
    try {
      final dbPath = await getDatabasesPath();
      final dir = Directory(dbPath);
      if (!await dir.exists()) return;
      await for (final entry in dir.list()) {
        try {
          if (entry is File) {
            await entry.delete();
          } else if (entry is Directory) {
            await entry.delete(recursive: true);
          }
        } catch (_) {
          // ignore individual file delete errors
        }
      }
    } catch (_) {
      // ignore; best-effort
    }
  }

  /// Clear Firestore local persistence cache. May throw on some platforms
  /// if persistence is not enabled — it's wrapped for best-effort usage.
  Future<void> clearFirestorePersistence() async {
    try {
      await FirebaseFirestore.instance.clearPersistence();
    } catch (_) {
      // ignore failures; not critical
    }
  }

  /// Delete temporary/cache directory (images, downloads, etc.).
  Future<void> clearTemporaryDirectory() async {
    try {
      final tmp = await getTemporaryDirectory();
      if (await tmp.exists()) {
        await tmp.delete(recursive: true);
      }
    } catch (_) {
      // ignore
    }
  }

  /// Run all local clear operations (best-effort).
  Future<void> clearAllLocalCaches() async {
    await clearSharedPreferences();
    await deleteSqliteDatabases();
    await clearTemporaryDirectory();
    await clearFirestorePersistence();
  }
}
