import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_editor/video_editor.dart';

class VideoTrimPage extends StatefulWidget {
  final String videoPath;
  const VideoTrimPage({super.key, required this.videoPath});

  @override
  State<VideoTrimPage> createState() => _VideoTrimPageState();
}

class _VideoTrimPageState extends State<VideoTrimPage> {
  late final VideoEditorController _controller;
  late Future<void> _initializeVideo;

  @override
  void initState() {
    super.initState();
    _controller = VideoEditorController.file(
      File(widget.videoPath),
      minDuration: const Duration(seconds: 1),
      maxDuration: const Duration(minutes: 5),
    );
    _initializeVideo = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onExport() async {
    final start = _controller.startTrim;
    final end = _controller.endTrim;
    Navigator.pop(context, {
      'path': widget.videoPath,
      'start': start,
      'end': end,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Trim Video'),
        backgroundColor: Colors.black,
      ),
      body: FutureBuilder(
        future: _initializeVideo,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading video: ${snapshot.error}',
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          // ✅ Use SafeArea + SingleChildScrollView to prevent overflow
          return SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AspectRatio(
                      aspectRatio: _controller.video.value.aspectRatio,
                      child: CropGridViewer.preview(controller: _controller),
                    ),
                    const SizedBox(height: 20),

                    // Trim Slider in a constrained box
                    SizedBox(
                      height: 80,
                      child: TrimSlider(
                        controller: _controller,
                        height: 60,
                        horizontalMargin: 20,
                      ),
                    ),

                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _onExport,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 14,
                        ),
                      ),
                      child: const Text(
                        'Confirm Trim',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
