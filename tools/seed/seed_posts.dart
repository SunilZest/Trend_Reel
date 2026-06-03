// Seeder for the `posts` collection. Creates demo posts with image URLs.
// Usage: dart run tools/seed/seed_posts.dart [count]

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:io';

Future<void> main(List<String> args) async {
  final count = args.isNotEmpty ? int.tryParse(args[0]) ?? 5 : 5;

  // Initialize Firebase
  await Firebase.initializeApp();
  final db = FirebaseFirestore.instance;

  final emulator = Platform.environment['FIRESTORE_EMULATOR_HOST'] ?? 'localhost:8080';
  final parts = emulator.split(':');
  final host = parts[0];
  final port = int.tryParse(parts.length > 1 ? parts[1] : '8080') ?? 8080;

  try {
    db.useFirestoreEmulator(host, port);
    print('Connected to Firestore emulator at $host:$port');
  } catch (e) {
    print('Could not connect to emulator via SDK API: $e');
  }

  final col = db.collection('posts');

  for (var i = 0; i < count; i++) {
    final now = DateTime.now().toUtc().subtract(Duration(minutes: i));
    final data = {
      'username': 'demo_user_$i',
      'profileImage': 'https://picsum.photos/seed/profile$i/200',
      'imageUrl': 'https://picsum.photos/seed/post$i/800/450',
      'caption': 'Demo post #$i — lovely picture!',
      'likes': (5 + i * 3),
      'comments': (1 + i),
      'createdAt': Timestamp.fromDate(now),
    };
    final docRef = await col.add(data);
    print('Created post ${docRef.id}');
  }

  print('Seeding posts complete: $count posts created.');
}
