import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

const int totalEpisodes = 148;

/// مصدر الفيديو: ملفات MP4 مباشرة (تم التحقق منها — تعمل وتدعم التقديم).
String episodeUrl(int episode) =>
    'https://pub-b534f19ddae84293ae0e0fb360695fcf.r2.dev/hxh2011/$episode.mp4';

String formatDuration(Duration d) {
  final totalSeconds = d.inSeconds;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HxhApp());
}

class HxhApp extends StatelessWidget {
  const HxhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'القناص',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1F14),
        primaryColor: const Color(0xFF2ECC71),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2ECC71),
          secondary: Color(0xFF27AE60),
          surface: Color(0xFF12291C),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0B1F14),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        sliderTheme: const SliderThemeData(
          activeTrackColor: Color(0xFF2ECC71),
          inactiveTrackColor: Colors.white24,
          thumbColor: Color(0xFF2ECC71),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _lastEpisode;
  int _lastPositionSeconds = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _lastEpisode = prefs.getInt('last_episode');
      _lastPositionSeconds = prefs.getInt('last_position_seconds') ?? 0;
      _loading = false;
    });
  }

  Future<void> _openEpisode(int episode) async {
    final prefs = await SharedPreferences.getInstance();
    final resumeSeconds = prefs.getInt('pos_ep_$episode') ?? 0;
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WatchScreen(
          episode: episode,
          startSeconds: resumeSeconds,
        ),
      ),
    );
    _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              'القناص',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              'هنتر x هنتر 2011 — مدبلج عربي',
              style: TextStyle(fontSize: 13, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_lastEpisode != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                    child: Card(
                      color: const Color(0xFF1E5C38),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _openEpisode(_lastEpisode!),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              const Icon(Icons.play_circle_fill,
                                  size: 48, color: Colors.white),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'متابعة المشاهدة',
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      _lastPositionSeconds > 0
                                          ? 'الحلقة $_lastEpisode • توقفت عند ${formatDuration(Duration(seconds: _lastPositionSeconds))}'
                                          : 'الحلقة $_lastEpisode',
                                      style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_left,
                                  color: Colors.white70),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Text(
                    'كل الحلقات (148 حلقة)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.6,
                    ),
                    itemCount: totalEpisodes,
                    itemBuilder: (context, index) {
                      final episode = index + 1;
                      final isLast = episode == _lastEpisode;
                      return Card(
                        color: isLast
                            ? const Color(0xFF1E5C38)
                            : const Color(0xFF12291C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: isLast
                              ? const BorderSide(
                                  color: Color(0xFF2ECC71), width: 2)
                              : BorderSide.none,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openEpisode(episode),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'الحلقة $episode',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                if (isLast)
                                  const Text(
                                    'آخر مشاهدة',
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.white70),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class WatchScreen extends StatefulWidget {
  final int episode;
  final int startSeconds;

  const WatchScreen(
      {super.key, required this.episode, this.startSeconds = 0});

  @override
  State<WatchScreen> createState() => _WatchScreenState();
}

class _WatchScreenState extends State<WatchScreen> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _error = false;
  bool _showControls = true;
  bool _isFullscreen = false;
  bool _autoAdvanced = false;
  double _speed = 1.0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  Timer? _saveTimer;
  Timer? _hideControlsTimer;

  static const List<double> _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _initVideo();
    _saveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _saveProgress();
    });
  }

  Future<void> _initVideo() async {
    final controller =
        VideoPlayerController.networkUrl(Uri.parse(episodeUrl(widget.episode)));
    _controller = controller;
    controller.addListener(_onVideoUpdate);
    try {
      await controller.initialize();
      if (!mounted) return;
      if (widget.startSeconds > 0) {
        final start = Duration(seconds: widget.startSeconds);
        if (start < controller.value.duration) {
          await controller.seekTo(start);
        }
      }
      setState(() {
        _initialized = true;
        _duration = controller.value.duration;
      });
      await controller.play();
      _scheduleHideControls();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
      });
    }
  }

  void _onVideoUpdate() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    final value = controller.value;
    final position = value.position;
    final duration = value.duration;
    // إعادة بناء الواجهة فقط عند تغيّر الثانية المعروضة.
    if (position.inSeconds != _position.inSeconds ||
        duration.inSeconds != _duration.inSeconds) {
      setState(() {
        _position = position;
        _duration = duration;
      });
    }
    // التشغيل التلقائي للحلقة التالية عند الانتهاء.
    if (!_autoAdvanced &&
        duration.inMilliseconds > 0 &&
        position >= duration &&
        !value.isPlaying) {
      _autoAdvanced = true;
      _goToEpisode(widget.episode + 1);
    }
  }

  Future<void> _saveProgress() async {
    final controller = _controller;
    if (controller == null || !_initialized) return;
    final position = controller.value.position;
    final duration = controller.value.duration;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_episode', widget.episode);
    // إذا كانت الحلقة شبه منتهية، نصفّر الموضع لتبدأ من جديد لاحقاً.
    final finished = duration.inMilliseconds > 0 &&
        position >= duration - const Duration(seconds: 10);
    final seconds = finished ? 0 : position.inSeconds;
    await prefs.setInt('pos_ep_${widget.episode}', seconds);
    await prefs.setInt('last_position_seconds', seconds);
    await prefs.setInt('dur_ep_${widget.episode}', duration.inSeconds);
  }

  void _scheduleHideControls() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      final controller = _controller;
      if (controller != null &&
          controller.value.isPlaying &&
          _showControls) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    if (_showControls) _scheduleHideControls();
  }

  Future<void> _togglePlayPause() async {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.isPlaying) {
      await controller.pause();
      await _saveProgress();
    } else {
      await controller.play();
      _scheduleHideControls();
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleFullscreen() async {
    final toFullscreen = !_isFullscreen;
    setState(() {
      _isFullscreen = toFullscreen;
    });
    if (toFullscreen) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  void _cycleSpeed() {
    final currentIndex = _speeds.indexOf(_speed);
    final nextIndex = (currentIndex + 1) % _speeds.length;
    final next = _speeds[nextIndex];
    _controller?.setPlaybackSpeed(next);
    setState(() {
      _speed = next;
    });
  }

  void _goToEpisode(int episode) {
    if (episode < 1 || episode > totalEpisodes) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('هذه آخر حلقة')),
        );
      }
      return;
    }
    _saveProgress();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => WatchScreen(episode: episode),
      ),
    );
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _hideControlsTimer?.cancel();
    _saveProgress();
    _controller?.removeListener(_onVideoUpdate);
    _controller?.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Widget _buildVideoArea() {
    if (_error) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              const Text(
                'تعذّر تشغيل الحلقة — تحقق من الاتصال',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _error = false;
                    _initialized = false;
                  });
                  _initVideo();
                },
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }
    if (!_initialized || _controller == null) {
      return Container(
        color: Colors.black,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return GestureDetector(
      onTap: _toggleControls,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: _controller!.value.aspectRatio,
            child: VideoPlayer(_controller!),
          ),
          if (!_controller!.value.isPlaying && _showControls)
            Container(
              decoration: const BoxDecoration(
                color: Colors.black45,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                iconSize: 64,
                color: Colors.white,
                icon: const Icon(Icons.play_arrow),
                onPressed: _togglePlayPause,
              ),
            ),
          if (_controller!.value.isBuffering)
            const CircularProgressIndicator(),
        ],
      ),
    );
  }

  Widget _buildControls() {
    final controller = _controller;
    final isPlaying = controller?.value.isPlaying ?? false;
    final maxSeconds = _duration.inSeconds.toDouble();
    final currentSeconds =
        _position.inSeconds.toDouble().clamp(0.0, maxSeconds);
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(formatDuration(_position),
                  style: const TextStyle(fontSize: 13)),
              Expanded(
                child: Slider(
                  value: maxSeconds > 0 ? currentSeconds : 0,
                  max: maxSeconds > 0 ? maxSeconds : 1,
                  onChanged: (value) {
                    controller?.seekTo(Duration(seconds: value.toInt()));
                  },
                ),
              ),
              Text(formatDuration(_duration),
                  style: const TextStyle(fontSize: 13)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                iconSize: 36,
                tooltip: 'الحلقة السابقة',
                icon: const Icon(Icons.skip_previous),
                onPressed: widget.episode > 1
                    ? () => _goToEpisode(widget.episode - 1)
                    : null,
              ),
              const SizedBox(width: 8),
              IconButton(
                iconSize: 48,
                tooltip: isPlaying ? 'إيقاف' : 'تشغيل',
                icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: _togglePlayPause,
              ),
              const SizedBox(width: 8),
              IconButton(
                iconSize: 36,
                tooltip: 'الحلقة التالية',
                icon: const Icon(Icons.skip_next),
                onPressed: widget.episode < totalEpisodes
                    ? () => _goToEpisode(widget.episode + 1)
                    : null,
              ),
              const Spacer(),
              TextButton(
                onPressed: _cycleSpeed,
                child: Text(
                  '${_speed}x',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                iconSize: 30,
                tooltip: 'ملء الشاشة',
                icon: Icon(_isFullscreen
                    ? Icons.fullscreen_exit
                    : Icons.fullscreen),
                onPressed: _toggleFullscreen,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isFullscreen) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Center(child: _buildVideoArea()),
              if (_showControls)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _buildControls(),
                ),
              if (_showControls)
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: _toggleFullscreen,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('الحلقة ${widget.episode}'),
      ),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _buildVideoArea(),
          ),
          _buildControls(),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: widget.episode > 1
                      ? () => _goToEpisode(widget.episode - 1)
                      : null,
                  icon: const Icon(Icons.skip_previous),
                  label: const Text('السابقة'),
                ),
                Text(
                  'الحلقة ${widget.episode} من $totalEpisodes',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: widget.episode < totalEpisodes
                      ? () => _goToEpisode(widget.episode + 1)
                      : null,
                  icon: const Icon(Icons.skip_next),
                  label: const Text('التالية'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
