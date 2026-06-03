// Run this script to seed the local Firestore emulator with demo 'reels' documents.
// Usage: dart run tools/seed/seed_emulator.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:io';

Future<void> main(List<String> args) async {
  // Optional: pass number of items to create as first arg
  final count = args.isNotEmpty ? int.tryParse(args[0]) ?? 5 : 5;

  // Set FIRESTORE_EMULATOR_HOST to connect to emulator; default localhost:8080
  final hostEnv = Platform.environment['FIRESTORE_EMULATOR_HOST'];
  if (hostEnv == null) {
    // If not set, prompt the user and set to localhost:8080
    print('FIRESTORE_EMULATOR_HOST not set. Assuming localhost:8080');
    // Note: the cloud_firestore package reads this env var when using the emulator in native apps.
  }

  // Initialize Firebase (for CLI scripts, options aren't strictly required for emulator)
  await Firebase.initializeApp();
  final db = FirebaseFirestore.instance;

  // If running outside Flutter, ensure we use emulator settings if env var present
  final emulator = Platform.environment['FIRESTORE_EMULATOR_HOST'] ?? 'localhost:8080';
  final parts = emulator.split(':');
  final host = parts[0];
  final port = int.tryParse(parts.length > 1 ? parts[1] : '8080') ?? 8080;
  try {
    db.useFirestoreEmulator(host, port);
    print('Connected to Firestore emulator at $host:$port');
  } catch (e) {
    print('Failed to connect to emulator via API: $e');
  }

  final collection = db.collection('reels');

  for (var i = 0; i < count; i++) {
    final doc = collection.doc();
    final now = DateTime.now().toUtc();
    await doc.set({
      'username': 'demo_user_$i',
      'profileImage': 'https://picsum.photos/seed/profile$i/200',
      'videoUrl': 'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4',
      'caption': 'Demo reel #$i — check out this cool clip!',
      'likes': (10 + i * 5),
      'comments': (2 + i),
      'createdAt': Timestamp.fromDate(now.subtract(Duration(minutes: i))),
    });
    print('Created demo reel ${doc.id}');
  }

  print('Seeding complete: $count demo reels created.');
}
