import 'package:cloud_firestore/cloud_firestore.dart';

class Reel {
  final String id;
  final String username;
  final String profileImage;
  final String videoUrl;
  final String caption;
  final String title;
  final String description;
  final int likes;
  final int comments;
  final DateTime createdAt;

  Reel({
    required this.id,
    required this.username,
    required this.profileImage,
    required this.videoUrl,
    required this.caption,
    required this.title,
    required this.description,
    required this.likes,
    required this.comments,
    required this.createdAt,
  });

  factory Reel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Reel(
      id: doc.id,
      username: data['username'] ?? '',
      profileImage: data['profileImage'] ?? '',
      videoUrl: data['videoUrl'] ?? '',
      caption: data['caption'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      likes: (data['likes'] ?? 0) as int,
      comments: (data['comments'] ?? 0) as int,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'profileImage': profileImage,
      'videoUrl': videoUrl,
      'caption': caption,
      'title': title,
      'description': description,
      'likes': likes,
      'comments': comments,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
