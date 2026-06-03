import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/firestore_service.dart';
import '../models/post_model.dart';
import '../core/theme.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = Get.find<FirestoreService>();
    return StreamBuilder<List<Post>>(
      stream: svc.streamPosts(limit: 20),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final posts = snap.data ?? [];
        if (posts.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('No posts yet', style: TextStyle(fontSize: 18)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => Get.toNamed('/add'),
                  child: const Text('Add First Post'),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 12, bottom: 80),
          itemCount: posts.length,
          itemBuilder: (context, i) {
            final p = posts[i];
            return Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: CircleAvatar(backgroundImage: NetworkImage(p.profileImage)),
                    title: Text(p.username),
                    subtitle: Text('${p.likes} likes • ${p.comments} comments'),
                    trailing: IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
                  ),
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(p.imageUrl, fit: BoxFit.cover),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.transparent, Color(0x88000000)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 12,
                          bottom: 12,
                          right: 12,
                          child: Text(p.caption, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                        )
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border, color: AppTheme.primary)),
                        const SizedBox(width: 8),
                        IconButton(onPressed: () {}, icon: const Icon(Icons.chat_bubble_outline)),
                        const Spacer(),
                        IconButton(onPressed: () {}, icon: const Icon(Icons.share)),
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}
