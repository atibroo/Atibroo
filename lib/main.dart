import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AtibrooApp());
}

class AtibrooApp extends StatelessWidget {
  const AtibrooApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Atibroo',
      home: VideoHome(),
    );
  }
}

/// One video in the feed.
///
/// The list is still hard-coded sample content; replace [sampleVideos]
/// with data from a backend when accounts and uploads are added.
class VideoData {
  final String url;
  final String username;
  final String captionArabic;
  final String captionEnglish;

  const VideoData({
    required this.url,
    required this.username,
    required this.captionArabic,
    required this.captionEnglish,
  });
}

const List<VideoData> sampleVideos = [
  VideoData(
    url: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    username: '@Atibroo',
    captionArabic: 'مرحباً بك في Atibroo 🎬',
    captionEnglish: 'Welcome to Atibroo 🎬',
  ),
  VideoData(
    url:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    username: '@Atibroo',
    captionArabic: 'فيديو تجريبي: Big Buck Bunny',
    captionEnglish: 'Sample video: Big Buck Bunny',
  ),
  VideoData(
    url:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
    username: '@Atibroo',
    captionArabic: 'فيديو تجريبي: Elephants Dream',
    captionEnglish: 'Sample video: Elephants Dream',
  ),
];

class VideoHome extends StatefulWidget {
  const VideoHome({super.key});

  @override
  State<VideoHome> createState() => _VideoHomeState();
}

class _VideoHomeState extends State<VideoHome> {
  bool arabic = true;
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: sampleVideos.length,
            onPageChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return VideoItem(
                key: ValueKey(index),
                video: sampleVideos[index],
                active: index == currentIndex,
                arabic: arabic,
              );
            },
          ),
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: Center(
              child: Column(
                children: [
                  const Text(
                    'Atibroo',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    arabic ? 'المتابَعون  |  لك' : 'Following  |  For You',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 45,
            right: 10,
            child: IconButton(
              tooltip: arabic ? 'English' : 'العربية',
              icon: const Icon(
                Icons.language,
                color: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  arabic = !arabic;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}

class VideoItem extends StatefulWidget {
  final VideoData video;
  final bool active;
  final bool arabic;

  const VideoItem({
    super.key,
    required this.video,
    required this.active,
    required this.arabic,
  });

  @override
  State<VideoItem> createState() => _VideoItemState();
}

class _VideoItemState extends State<VideoItem> {
  late VideoPlayerController controller;
  bool liked = false;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _createController();
    _initialize();
  }

  void _createController() {
    controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.video.url),
    );
    controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (controller.value.hasError && !hasError && mounted) {
      setState(() {
        hasError = true;
      });
    }
  }

  Future<void> _initialize() async {
    try {
      await controller.initialize();
      if (!mounted) return;
      await controller.setLooping(true);
      if (widget.active) {
        await controller.play();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          hasError = true;
        });
      }
      return;
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _retry() async {
    controller.removeListener(_onControllerChanged);
    await controller.dispose();
    if (!mounted) return;
    setState(() {
      hasError = false;
    });
    _createController();
    await _initialize();
  }

  @override
  void didUpdateWidget(VideoItem oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only react when this page becomes active/inactive, so toggling the
    // language does not restart playback.
    if (oldWidget.active == widget.active) return;
    if (!controller.value.isInitialized || hasError) return;

    if (widget.active) {
      controller.play();
    } else {
      controller.pause();
    }
  }

  @override
  void dispose() {
    controller.removeListener(_onControllerChanged);
    controller.dispose();
    super.dispose();
  }

  void _showComingSoon(String featureArabic, String featureEnglish) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.arabic
              ? '$featureArabic قادمة قريبًا'
              : '$featureEnglish coming soon',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initialized = controller.value.isInitialized && !hasError;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (hasError)
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  widget.arabic
                      ? 'تعذّر تحميل الفيديو. تحقق من الإنترنت.'
                      : 'Could not load the video. Check your connection.',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _retry,
                  icon: const Icon(Icons.refresh),
                  label: Text(widget.arabic ? 'إعادة المحاولة' : 'Retry'),
                ),
              ],
            ),
          )
        else if (initialized)
          GestureDetector(
            onTap: () {
              if (controller.value.isPlaying) {
                controller.pause();
              } else {
                controller.play();
              }
              setState(() {});
            },
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: controller.value.size.width,
                height: controller.value.size.height,
                child: VideoPlayer(controller),
              ),
            ),
          )
        else
          const Center(
            child: CircularProgressIndicator(
              color: Colors.cyanAccent,
            ),
          ),
        if (initialized && !controller.value.isPlaying && widget.active)
          const Center(
            child: Icon(
              Icons.play_arrow,
              color: Colors.white70,
              size: 72,
            ),
          ),
        Positioned(
          right: 15,
          bottom: 120,
          child: Column(
            children: [
              IconButton(
                tooltip: widget.arabic ? 'إعجاب' : 'Like',
                icon: Icon(
                  Icons.favorite,
                  size: 35,
                  color: liked ? Colors.red : Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    liked = !liked;
                  });
                },
              ),
              const SizedBox(height: 20),
              IconButton(
                tooltip: widget.arabic ? 'التعليقات' : 'Comments',
                icon: const Icon(
                  Icons.comment,
                  color: Colors.white,
                  size: 35,
                ),
                onPressed: () => _showComingSoon('التعليقات', 'Comments'),
              ),
              const SizedBox(height: 20),
              IconButton(
                tooltip: widget.arabic ? 'مشاركة' : 'Share',
                icon: const Icon(
                  Icons.share,
                  color: Colors.white,
                  size: 35,
                ),
                onPressed: () => _showComingSoon('المشاركة', 'Sharing'),
              ),
            ],
          ),
        ),
        Positioned(
          left: 15,
          bottom: 80,
          child: Text(
            '${widget.video.username}\n'
            '${widget.arabic ? widget.video.captionArabic : widget.video.captionEnglish}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
            ),
          ),
        ),
        if (initialized)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: VideoProgressIndicator(
              controller,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: Colors.cyanAccent,
                bufferedColor: Colors.white38,
                backgroundColor: Colors.white24,
              ),
            ),
          ),
      ],
    );
  }
}
