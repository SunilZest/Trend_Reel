// Test upload script: attempts to initialize Firebase and write a single demo reel.
// Usage:
//   Set FIRESTORE_EMULATOR_HOST=localhost:8080 to target the emulator, then:
//     dart run tools/seed/test_upload.dart
//   Or run without the env var to write to production (be careful!).

import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../lib/firebase_options.dart' as options;

Future<void> main(List<String> args) async {
  print('Initializing Firebase...');
  await Firebase.initializeApp(
    options: options.DefaultFirebaseOptions.currentPlatform,
  );

  final db = FirebaseFirestore.instance;

  // If FIRESTORE_EMULATOR_HOST is set, use emulator
  final emulator = Platform.environment['FIRESTORE_EMULATOR_HOST'];
  if (emulator != null && emulator.isNotEmpty) {
    final parts = emulator.split(':');
    final host = parts[0];
    final port = int.tryParse(parts.length > 1 ? parts[1] : '8080') ?? 8080;
    db.useFirestoreEmulator(host, port);
    print('Using Firestore emulator at $host:$port');
  } else {
    print('No FIRESTORE_EMULATOR_HOST set — writing to production Cloud Firestore');
  }

  final collection = db.collection('reels');
  final now = DateTime.now().toUtc();
  final data = {
    'username': 'cli_tester',
    'profileImage': 'https://picsum.photos/seed/cli/200',
    'videoUrl': 'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_1mb.mp4',
    'title': 'CLI test upload',
    'description': 'Uploaded from test_upload.dart',
    'caption': 'CLI seed',
    'likes': 0,
    'comments': 0,
    'createdAt': now,
  };

  try {
    final ref = await collection.add(data);
    print('Upload successful: ${ref.id}');
  } catch (e, st) {
    print('Upload failed: $e\n$st');
    exitCode = 2;
  }
}
