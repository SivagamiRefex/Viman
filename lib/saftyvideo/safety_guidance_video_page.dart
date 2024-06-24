import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'SafetyQuestions.dart';

class SafetyGuidanceVideoPage extends StatefulWidget {
  @override
  _SafetyGuidanceVideoPageState createState() => _SafetyGuidanceVideoPageState();
}

class _SafetyGuidanceVideoPageState extends State<SafetyGuidanceVideoPage> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;

  @override
  void initState() {
    super.initState();
    _initializeVideoPlayer();
  }

  void _initializeVideoPlayer() async {
    try {
      _controller = VideoPlayerController.network(
        'https://nxtbot.refex.group/Safety.mp4',
      );
      await _controller.initialize();
      _controller.setLooping(false); // Set looping to false
      _controller.addListener(_videoPlayerListener); // Add listener for video end
      setState(() {});
    } catch (e) {
      print("Error initializing video player: $e");
    }
  }

  void _videoPlayerListener() {
    if (_controller.value.position >= _controller.value.duration) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => SafetyQuestions()), // Navigate to SafetyQuestions page
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_videoPlayerListener); // Remove listener to prevent memory leaks
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Safety Guidance Video'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Please Carefully watch the guidance video. We will ask you questions on it.',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Center(
              child: _controller != null && _controller.value.isInitialized
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        return Container(
                          width: constraints.maxWidth * 0.8,
                          height: constraints.maxHeight * 0.9,
                          child: AspectRatio(
                            aspectRatio: _controller.value.aspectRatio,
                            child: VideoPlayer(_controller),
                          ),
                        );
                      },
                    )
                  : CircularProgressIndicator(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            if (_controller.value.isPlaying) {
              _controller.pause();
            } else {
              _controller.play();
            }
          });
        },
        child: Icon(
          _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
        ),
      ),
    );
  }
}
