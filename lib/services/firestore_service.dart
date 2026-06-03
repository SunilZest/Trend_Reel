import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/reel_model.dart';
import '../models/post_model.dart';
import '../core/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  FirestoreService() {    }

  Stream<List<Reel>> streamReels({int limit = AppConstants.pageSize, DocumentSnapshot? startAfter}) {
    Query q = _db.collection(AppConstants.reelsCollection).orderBy('createdAt', descending: true).limit(limit);
    if (startAfter != null) q = q.startAfterDocument(startAfter);
    return q.snapshots().map((snap) => snap.docs.map((d) => Reel.fromDoc(d)).toList());
  }

  Future<List<Reel>> fetchReelsPage({int limit = AppConstants.pageSize, DocumentSnapshot? startAfter}) async {
    Query q = _db.collection(AppConstants.reelsCollection).orderBy('createdAt', descending: true).limit(limit);
    if (startAfter != null) q = q.startAfterDocument(startAfter);
    final snap = await q.get();
    return snap.docs.map((d) => Reel.fromDoc(d)).toList();
  }

  /// Return the raw [QuerySnapshot] for reels. Caller can inspect `docs` to
  /// obtain `DocumentSnapshot` instances for pagination bookkeeping.
  Future<QuerySnapshot> fetchReelsSnapshot({int limit = AppConstants.pageSize, DocumentSnapshot? startAfter}) async {
    Query q = _db.collection(AppConstants.reelsCollection).orderBy('createdAt', descending: true).limit(limit);
    if (startAfter != null) q = q.startAfterDocument(startAfter);
    return await q.get();
  }

  /// Add a new reel document using a map payload.
  Future<DocumentReference> addReelData(Map<String, dynamic> data) async {
    try {
      // Normalize DateTime fields to `Timestamp` which Firestore expects.
      final payload = Map<String, dynamic>.from(data);
      if (payload.containsKey('createdAt') && payload['createdAt'] is DateTime) {
        payload['createdAt'] = Timestamp.fromDate(payload['createdAt'] as DateTime);
      }
      final ref = await _db.collection(AppConstants.reelsCollection).add(payload);
      // ignore: avoid_print
      print('Firestore: added reel ${ref.id} to ${AppConstants.reelsCollection}');
      return ref;
    } catch (e, st) {
      // ignore: avoid_print
      print('Firestore: failed to add reel: $e\n$st');
      rethrow;
    }
  }

  /// Convenience: add from a `Reel` model (ignores `id` field).
  Future<DocumentReference> addReel(Reel reel) async {
    return addReelData(reel.toMap());
  }

  // POSTS
  Stream<List<Post>> streamPosts({int limit = AppConstants.pageSize, DocumentSnapshot? startAfter}) {
    Query q = _db.collection(AppConstants.postsCollection).orderBy('createdAt', descending: true).limit(limit);
    if (startAfter != null) q = q.startAfterDocument(startAfter);
    return q.snapshots().map((snap) => snap.docs.map((d) => Post.fromDoc(d)).toList());
  }

  Future<DocumentReference> addPostData(Map<String, dynamic> data) async {
    try {
      final ref = await _db.collection(AppConstants.postsCollection).add(data);
      // Debug log for successful create
      // ignore: avoid_print
      print('Firestore: added post ${ref.id} to ${AppConstants.postsCollection}');
      return ref;
    } catch (e, st) {
      // ignore: avoid_print
      print('Firestore: failed to add post: $e\n$st');
      rethrow;
    }
  }

  Future<DocumentReference> addPost(Post post) async {
    return addPostData(post.toMap());
  }

  /// Delete all documents in [collectionPath] in batches.
  ///
  /// WARNING: This permanently removes documents. Call only from a secured
  /// admin/debug context and ensure you have backups if needed.
  Future<void> clearCollection(String collectionPath, {int batchSize = 500}) async {
    final coll = _db.collection(collectionPath);
    while (true) {
      final snap = await coll.limit(batchSize).get();
      if (snap.docs.isEmpty) return;
      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      if (snap.docs.length < batchSize) return;
    }
  }

  /// Convenience helpers for app collections
  Future<void> clearReels({int batchSize = 500}) => clearCollection(AppConstants.reelsCollection, batchSize: batchSize);
  Future<void> clearPosts({int batchSize = 500}) => clearCollection(AppConstants.postsCollection, batchSize: batchSize);

  /// Clear all app collections (reels + posts).
  Future<void> clearAllData({int batchSize = 500}) async {
    await clearReels(batchSize: batchSize);
    await clearPosts(batchSize: batchSize);
  }

  /// Clear collections and optionally re-add provided items.
  /// Use with caution: this deletes data permanently before re-adding.
  Future<void> refreshData({List<Reel>? reels, List<Post>? posts, int batchSize = 500}) async {
    await clearAllData(batchSize: batchSize);
    if (reels != null) {
      for (final r in reels) {
        await addReel(r);
      }
    }
    if (posts != null) {
      for (final p in posts) {
        await addPost(p);
      }
    }
  }
}
