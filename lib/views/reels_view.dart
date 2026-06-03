import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../controllers/reel_controller.dart';
import '../widgets/video_player_widget.dart';
import '../widgets/clear_reels_button.dart';
import 'add_reel_view.dart';

class ReelsView extends StatefulWidget {
  const ReelsView({super.key});

  @override
  State<ReelsView> createState() => _ReelsViewState();
}

class _ReelsViewState extends State<ReelsView> {
  @override
  void initState() {
    super.initState();
    // Use edge-to-edge system UI so app bar and bottom nav remain visible.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ReelController>();
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Obx(() {
        if (c.isLoading.value && c.reels.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
    
        if (c.reels.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                  Text('No reels yet', style: TextStyle(fontSize: 18, color: Theme.of(context).textTheme.bodyMedium?.color)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => Get.to(() => const AddReelView()),
                  child: const Text('Add demo reel'),
                ),
              ],
            ),
          );
        }
    
        return PageView.builder(
          controller: c.pageController,
          scrollDirection: Axis.vertical,
          itemCount: c.reels.length,
          onPageChanged: (idx) => c.setCurrentIndex(idx),
          itemBuilder: (context, index) {
            final reel = c.reels[index];
            return SizedBox.expand(
              child: Stack(
                fit: StackFit.expand,
                children: [
                VideoPlayerWidget(
                  key: ValueKey(reel.id),
                  videoUrl: reel.videoUrl,
                  autoPlay: index == c.currentIndex.value,
                ),
                if (kDebugMode)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: SafeArea(child: ClearReelsButton()),
                  ),
                Positioned(
                  left: 12,
                  bottom: 48,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (reel.title.isNotEmpty)
                        Text(
                          reel.title,
                          style: TextStyle(
                            color: Theme.of(context).textTheme.headlineSmall?.color,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        '@${reel.username}',
                        style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7)),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.7,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (reel.description.isNotEmpty)
                              Text(
                                reel.description,
                                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7)),
                              ),
                            if (reel.caption.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                reel.caption,
                                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 48,
                  child: Column(
                    children: [
                      CircleAvatar(radius: 28, backgroundImage: NetworkImage(reel.profileImage)),
                      const SizedBox(height: 16),
                      _ActionButton(icon: Icons.favorite, label: '${reel.likes}'),
                      const SizedBox(height: 12),
                      _ActionButton(icon: Icons.comment, label: '${reel.comments}'),
                      const SizedBox(height: 12),
                      _ActionButton(icon: Icons.share, label: 'Share'),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: () {}, child: const Text('Follow')),
                    ],
                  ),
                ),
              ],
            ));
          },
        );
      }),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ActionButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 32),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}
