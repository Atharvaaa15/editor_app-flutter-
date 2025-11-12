import 'dart:io';
import 'package:editor_app/video_trim_page.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPreviewPage extends StatefulWidget {
  final String videoPath;
  const VideoPreviewPage({super.key, required this.videoPath});

  @override
  State<VideoPreviewPage> createState() => _VideoPreviewPageState();
}

class _VideoPreviewPageState extends State<VideoPreviewPage> {
  late VideoPlayerController _controller;
  double _rotationTurns = 0; // 0.25 = 90°, 0.5 = 180°, etc.

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.videoPath))
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
    });
  }

  void _rotateVideo() {
    setState(() {
      _rotationTurns += 0.25;
    });
  }

  void _trimVideo() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Trim feature coming soon")));
  }

  @override
  Widget build(BuildContext context) {
    final bool isInitialized = _controller.value.isInitialized;
    final double aspectRatio = isInitialized
        ? _controller.value.aspectRatio
        : 9 / 16;

    // If rotated 90° or 270°, flip aspect ratio
    final bool isRotated = (_rotationTurns % 0.5).abs() < 0.001;
    final double adjustedAspectRatio = isRotated
        ? aspectRatio
        : 1 / aspectRatio;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Preview Video"),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isInitialized)
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: adjustedAspectRatio,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: _controller.value.size.width,
                      height: _controller.value.size.height,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Apply rotation safely
                          AnimatedRotation(
                            turns: _rotationTurns,
                            duration: const Duration(milliseconds: 300),
                            child: VideoPlayer(_controller),
                          ),

                          // Tap overlay for play/pause
                          GestureDetector(
                            onTap: _togglePlayPause,
                            child: AnimatedOpacity(
                              opacity: _controller.value.isPlaying ? 0 : 1,
                              duration: const Duration(milliseconds: 300),
                              child: Container(
                                color: Colors.black45,
                                child: const Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 80,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            const Expanded(child: Center(child: CircularProgressIndicator())),

          // Seek bar
          if (isInitialized)
            VideoProgressIndicator(
              _controller,
              allowScrubbing: true,
              colors: VideoProgressColors(
                playedColor: Colors.deepPurple,
                bufferedColor: Colors.grey,
                backgroundColor: Colors.white12,
              ),
            ),

          const SizedBox(height: 10),

          // Bottom buttons
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  onPressed: _goToTrimPage,
                  icon: const Icon(Icons.cut, color: Colors.white),
                  label: const Text(
                    "Trim",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                TextButton.icon(
                  onPressed: _rotateVideo,
                  icon: const Icon(Icons.rotate_right, color: Colors.white),
                  label: const Text(
                    "Rotate",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _goToTrimPage() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoTrimPage(videoPath: widget.videoPath),
      ),
    );
    if (result != null) {
      // result contains trimmed start/end
      final trimmedStart = result['start'] as Duration;
      final trimmedEnd = result['end'] as Duration;
      print('Trim from $trimmedStart to $trimmedEnd');
      // You can reload or preview trimmed portion here if you like
    }
  }
}
