import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YouTube Playlist Player',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const YouTubePlaylistScreen(),
    );
  }
}

class YouTubePlaylistScreen extends StatefulWidget {
  const YouTubePlaylistScreen({super.key});

  @override
  State<YouTubePlaylistScreen> createState() => _YouTubePlaylistScreenState();
}

class _YouTubePlaylistScreenState extends State<YouTubePlaylistScreen> {
  late YoutubePlayerController _controller;
  int _currentIndex = 0;
  bool _isPlaying = false;

  // 🔹 Daftar video (kamu bisa ubah judul & URL-nya)
  final List<Map<String, String>> _videos = [
    {'title': 'Rahasia Kucing', 'url': 'https://www.youtube.com/watch?v=UCcfyTjGMGc'},
    {'title': 'Misteri Lautan', 'url': 'https://www.youtube.com/watch?v=INlkyYcvgeg'},
    {'title': 'Misteri Atlantis', 'url': 'https://www.youtube.com/watch?v=yeeW5XTeH4k'},
    {'title': 'Keajaiban Bawah Laut', 'url': 'https://www.youtube.com/watch?v=obn4RoMgbNk'},
    {'title': 'Kehidupan di Dasar Laut', 'url': 'https://www.youtube.com/watch?v=_i1RiPG-r0k'},
    {'title': 'Eksplorasi Samudra', 'url': 'https://www.youtube.com/watch?v=N0r4CLECPFQ'},
    {'title': 'Lagu Rock Terbaik', 'url': 'https://www.youtube.com/watch?v=A7ry4cx6HfY'},
  ];

  @override
  void initState() {
    super.initState();
    _initPlayer(_videos[_currentIndex]['url']!);
  }

  void _initPlayer(String url) {
    final videoId = YoutubePlayerController.convertUrlToId(url)!;

    _controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        mute: false,
        enableCaption: false,
        showFullscreenButton: true,
      ),
    );

    // 🔹 Listener untuk memantau perubahan status player
    _controller.listen((event) async {
      final state = await _controller.playerState;
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  void _playVideo(int index) {
    setState(() {
      _currentIndex = index;
      final videoId = YoutubePlayerController.convertUrlToId(_videos[index]['url']!)!;
      _controller.loadVideoById(videoId: videoId);
      _isPlaying = true;
    });
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  void _togglePlayPause() async {
    final state = await _controller.playerState;
    if (state == PlayerState.playing) {
      _controller.pauseVideo();
    } else {
      _controller.playVideo();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 🔹 Background
          Image.asset(
            'assets/images/background.jpeg',
            fit: BoxFit.cover,
          ),

          // 🔹 Overlay gelap biar kontras
          Container(color: Colors.black.withOpacity(0.55)),

          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const Text(
                "🎬 YouTube Playlist Player",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              // 🔹 Player utama
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: YoutubePlayer(controller: _controller),
                ),
              ),
              const SizedBox(height: 20),

              // 🔹 Tombol Play / Pause
              ElevatedButton.icon(
                onPressed: _togglePlayPause,
                icon: Icon(
                  _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                  size: 28,
                ),
                label: Text(
                  _isPlaying ? "Pause Video" : "Play Video",
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),

              const SizedBox(height: 25),

              // 🔹 Daftar Playlist
              Expanded(
                child: ListView.builder(
                  itemCount: _videos.length,
                  itemBuilder: (context, index) {
                    final isActive = index == _currentIndex;
                    return Card(
                      color: isActive
                          ? Colors.redAccent.withOpacity(0.8)
                          : Colors.white.withOpacity(0.85),
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: ListTile(
                        leading: Icon(
                          isActive
                              ? (_isPlaying
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_fill)
                              : Icons.play_arrow_rounded,
                          color: isActive ? Colors.white : Colors.black87,
                          size: 30,
                        ),
                        title: Text(
                          _videos[index]['title']!,
                          style: TextStyle(
                            color: isActive ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () => _playVideo(index),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
