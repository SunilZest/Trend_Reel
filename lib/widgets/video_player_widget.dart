import 'dart:io';
import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;
  final bool autoPlay;

  const VideoPlayerWidget({super.key, required this.videoUrl, this.autoPlay = false});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _controller;
  bool _visible = false;
  bool _muted = true;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    // Support both remote URLs and local file paths.
    final uri = Uri.tryParse(widget.videoUrl);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      // Remote URL: use cache manager to download and cache the file
      final file = await DefaultCacheManager().getSingleFile(widget.videoUrl);
      _controller = VideoPlayerController.file(File(file.path));
    } else {
      // Treat as local file path
      final path = widget.videoUrl.replaceFirst('file://', '');
      _controller = VideoPlayerController.file(File(path));
    }
    await _controller!.initialize();
    _controller!.setLooping(true);
    _controller!.setVolume(_muted ? 0 : 1);
    if (widget.autoPlay) await _controller!.play();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    final visible = info.visibleFraction > 0.5;
    if (visible == _visible) return;
    _visible = visible;
    if (_visible) {
      _controller?.play();
    } else {
      _controller?.pause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: widget.key ?? Key(widget.videoUrl),
      onVisibilityChanged: _onVisibilityChanged,
      child: GestureDetector(
        onTap: () async {
          if (_controller == null) return;
          if (_controller!.value.isPlaying) {
            await _controller!.pause();
          } else {
            await _controller!.play();
          }
          setState(() {});
        },
        child: SizedBox.expand(
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_controller != null && _controller!.value.isInitialized)
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller!.value.size.width,
                    height: _controller!.value.size.height,
                    child: VideoPlayer(_controller!),
                  ),
                )
              else
                const Center(child: CircularProgressIndicator()),

              // Center play/pause button
              if (_controller != null && _controller!.value.isInitialized)
                Center(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _controller!.value.isPlaying ? 0.0 : 1.0,
                    child: GestureDetector(
                      onTap: () async {
                        if (_controller!.value.isPlaying) {
                          await _controller!.pause();
                        } else {
                          await _controller!.play();
                        }
                        setState(() {});
                      },
                      child: Container(
                        decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                        padding: const EdgeInsets.all(12),
                        child: Icon(
                          _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 56,
                        ),
                      ),
                    ),
                  ),
                ),

              Positioned(
                left: 12,
                top: 24,
                child: IconButton(
                  icon: Icon(_muted ? Icons.volume_off : Icons.volume_up, color: Colors.white),
                  onPressed: () {
                    setState(() {
                      _muted = !_muted;
                      _controller?.setVolume(_muted ? 0 : 1);
                    });
                  },
                ),
              ),

              if (_controller != null && _controller!.value.isInitialized)
                Positioned(
                  right: 12,
                  top: 24,
                  child: SizedBox(
                    width: 60,
                    child: VideoProgressIndicator(_controller!, allowScrubbing: false, colors: VideoProgressColors(playedColor: Colors.red)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}


