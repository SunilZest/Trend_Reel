import 'package:cloud_firestore/cloud_firestore.dart';

class Post {
  final String id;
  final String username;
  final String profileImage;
  final String imageUrl;
  final String caption;
  final int likes;
  final int comments;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.username,
    required this.profileImage,
    required this.imageUrl,
    required this.caption,
    required this.likes,
    required this.comments,
    required this.createdAt,
  });

  factory Post.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Post(
      id: doc.id,
      username: data['username'] ?? '',
      profileImage: data['profileImage'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      caption: data['caption'] ?? '',
      likes: (data['likes'] ?? 0) as int,
      comments: (data['comments'] ?? 0) as int,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'username': username,
        'profileImage': profileImage,
        'imageUrl': imageUrl,
        'caption': caption,
        'likes': likes,
        'comments': comments,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
