import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ویډیو پلیر',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

/// د ویډیو فایلونو لپاره ملاتړ شوي فارمټونه
const videoExtensions = {
  '.mp4',
  '.mkv',
  '.avi',
  '.mov',
  '.wmv',
  '.flv',
  '.webm',
  '.m4v',
  '.3gp',
  '.ts',
  '.mpeg',
  '.mpg',
};

bool isVideoFile(String path) {
  return videoExtensions.contains(p.extension(path).toLowerCase());
}

/// ==================== اصلي سکرین (فایل براوزر) ====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _permissionGranted = false;
  bool _loading = true;
  String? _error;

  List<Directory> _roots = [];
  Directory? _currentDir;
  List<FileSystemEntity> _items = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final granted = await _requestPermissions();
    if (!granted) {
      setState(() {
        _permissionGranted = false;
        _loading = false;
        _error = 'د حافظې اجازت نه دی ورکړل شوی. مهرباني وکړئ اجازت ورکړئ.';
      });
      return;
    }

    setState(() => _permissionGranted = true);
    await _loadRoots();
  }

  Future<bool> _requestPermissions() async {
    if (!Platform.isAndroid) return true;

    // Android 13+ (API 33+)
    final videos = await Permission.videos.request();
    if (videos.isGranted) return true;

    // زوړ Android
    final storage = await Permission.storage.request();
    if (storage.isGranted) return true;

    // ځینې تلیفونونه د manage external storage غواړي
    final manage = await Permission.manageExternalStorage.request();
    return manage.isGranted;
  }

  Future<void> _loadRoots() async {
    final roots = <Directory>[];

    try {
      // داخلي حافظه (معمولاً /storage/emulated/0)
      final external = await getExternalStorageDirectory();
      if (external != null) {
        // پورته لاړ شه تر /storage/emulated/0
        Directory root = external;
        while (root.parent.path != '/' &&
            !root.path.endsWith('/0') &&
            root.path.contains('emulated')) {
          root = root.parent;
        }
        if (await root.exists()) {
          roots.add(root);
        }
      }
    } catch (_) {}

    // ممکنه SD کارډ او نور ذخیره
    final possiblePaths = [
      '/storage/emulated/0',
      '/sdcard',
      '/storage/sdcard0',
      '/storage/sdcard1',
      '/mnt/sdcard',
      '/mnt/external_sd',
    ];

    // د /storage لاندې ټول فولډرونه وګوره (SD کارډونه معمولاً دلته وي)
    try {
      final storageDir = Directory('/storage');
      if (await storageDir.exists()) {
        final entities = await storageDir.list().toList();
        for (final e in entities) {
          if (e is Directory) {
            final name = p.basename(e.path);
            // emulated او self مه شمېره
            if (name != 'emulated' && name != 'self' && !name.startsWith('.')) {
              possiblePaths.add(e.path);
            }
          }
        }
      }
    } catch (_) {}

    for (final path in possiblePaths) {
      try {
        final dir = Directory(path);
        if (await dir.exists()) {
          // تکراري مه اضافه کوه
          if (!roots.any((r) => r.path == dir.path)) {
            roots.add(dir);
          }
        }
      } catch (_) {}
    }

    if (roots.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'هیڅ حافظه ونه موندل شوه.';
      });
      return;
    }

    setState(() {
      _roots = roots;
      _currentDir = null; // د ریښو لیست ښکاره کړه
      _loading = false;
    });
  }

  Future<void> _openDirectory(Directory dir) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final entities = await dir.list().toList();

      // فولډرونه او ویډیو فایلونه جلا کړه
      final folders = <Directory>[];
      final videos = <File>[];

      for (final e in entities) {
        final name = p.basename(e.path);
        if (name.startsWith('.')) continue; // پټ فایلونه پټ کړه

        try {
          if (e is Directory) {
            folders.add(e);
          } else if (e is File && isVideoFile(e.path)) {
            videos.add(e);
          }
        } catch (_) {}
      }

      // الفبايي ترتیب
      folders.sort((a, b) =>
          p.basename(a.path).toLowerCase().compareTo(p.basename(b.path).toLowerCase()));
      videos.sort((a, b) =>
          p.basename(a.path).toLowerCase().compareTo(p.basename(b.path).toLowerCase()));

      setState(() {
        _currentDir = dir;
        _items = [...folders, ...videos];
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'دا فولډر نه شي لوستل کېدای: $e';
      });
    }
  }

  void _goBack() {
    if (_currentDir == null) return;

    // که په ریښه کې یو، بېرته د ریښو لیست ته لاړ شه
    final isRoot = _roots.any((r) => r.path == _currentDir!.path);
    if (isRoot) {
      setState(() {
        _currentDir = null;
        _items = [];
      });
      return;
    }

    final parent = _currentDir!.parent;
    _openDirectory(parent);
  }

  void _playVideo(File file) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(file: file),
      ),
    );
  }

  String _friendlyRootName(Directory dir) {
    final path = dir.path;
    if (path.contains('emulated') || path == '/sdcard' || path.endsWith('/0')) {
      return '📱 داخلي حافظه';
    }
    return '💾 SD کارډ / ${p.basename(path)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentDir == null
              ? 'ویډیو پلیر'
              : p.basename(_currentDir!.path).isEmpty
                  ? _currentDir!.path
                  : p.basename(_currentDir!.path),
        ),
        leading: _currentDir != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _goBack,
              )
            : null,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (_currentDir != null) {
                _openDirectory(_currentDir!);
              } else {
                _init();
              }
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!_permissionGranted) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.folder_off, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              Text(
                _error ?? 'اجازت ته اړتیا ده',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _init,
                icon: const Icon(Icons.security),
                label: const Text('اجازت ورکړئ'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: openAppSettings,
                child: const Text('د اپ تنظیماتو ته لاړ شه'),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _init,
                child: const Text('بیا هڅه'),
              ),
            ],
          ),
        ),
      );
    }

    // د ریښو (حافظو) لیست
    if (_currentDir == null) {
      if (_roots.isEmpty) {
        return const Center(child: Text('هیڅ حافظه ونه موندل شوه'));
      }
      return ListView.builder(
        itemCount: _roots.length,
        itemBuilder: (context, index) {
          final root = _roots[index];
          return ListTile(
            leading: const Icon(Icons.storage, color: Colors.deepPurpleAccent),
            title: Text(_friendlyRootName(root)),
            subtitle: Text(root.path, style: const TextStyle(fontSize: 12)),
            onTap: () => _openDirectory(root),
          );
        },
      );
    }

    // د فولډر مینځپانګه
    if (_items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_open, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('دا فولډر خالي دی یا ویډیو نلري'),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        final name = p.basename(item.path);

        if (item is Directory) {
          return ListTile(
            leading: const Icon(Icons.folder, color: Colors.amber),
            title: Text(name),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openDirectory(item),
          );
        } else {
          // ویډیو فایل
          final file = item as File;
          return ListTile(
            leading: const Icon(Icons.movie, color: Colors.deepPurpleAccent),
            title: Text(name),
            subtitle: FutureBuilder<int>(
              future: file.length(),
              builder: (context, snap) {
                if (!snap.hasData) return const Text('...');
                return Text(_formatSize(snap.data!));
              },
            ),
            onTap: () => _playVideo(file),
          );
        }
      },
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

/// ==================== ویډیو پلیر سکرین ====================
class VideoPlayerScreen extends StatefulWidget {
  final File file;

  const VideoPlayerScreen({super.key, required this.file});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _isPlaying = false;
  bool _showControls = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _controller = VideoPlayerController.file(widget.file);
      await _controller.initialize();

      _controller.addListener(() {
        if (!mounted) return;
        final finished = _controller.value.position >= _controller.value.duration &&
            _controller.value.duration > Duration.zero;
        if (finished && _isPlaying) {
          setState(() => _isPlaying = false);
        }
      });

      setState(() {
        _isInitialized = true;
        _controller.play();
        _isPlaying = true;
      });
    } catch (e) {
      setState(() {
        _error = 'ویډیو نه شي پلی کېدای:\n$e';
      });
    }
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
        _isPlaying = false;
      } else {
        _controller.play();
        _isPlaying = true;
      }
    });
  }

  void _seekRelative(int seconds) {
    final pos = _controller.value.position + Duration(seconds: seconds);
    final duration = _controller.value.duration;
    if (pos < Duration.zero) {
      _controller.seekTo(Duration.zero);
    } else if (pos > duration) {
      _controller.seekTo(duration);
    } else {
      _controller.seekTo(pos);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        title: Text(
          p.basename(widget.file.path),
          style: const TextStyle(fontSize: 16),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : !_isInitialized
              ? const Center(child: CircularProgressIndicator(color: Colors.deepPurple))
              : GestureDetector(
                  onTap: () => setState(() => _showControls = !_showControls),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Center(
                        child: AspectRatio(
                          aspectRatio: _controller.value.aspectRatio,
                          child: VideoPlayer(_controller),
                        ),
                      ),
                      if (_showControls) ...[
                        // تیاره overlay
                        Container(color: Colors.black38),
                        // کنټرولونه
                        Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Progress + وخت
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                children: [
                                  VideoProgressIndicator(
                                    _controller,
                                    allowScrubbing: true,
                                    colors: const VideoProgressColors(
                                      playedColor: Colors.deepPurpleAccent,
                                      bufferedColor: Colors.white30,
                                      backgroundColor: Colors.white12,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  ValueListenableBuilder(
                                    valueListenable: _controller,
                                    builder: (context, VideoPlayerValue value, _) {
                                      return Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _formatDuration(value.position),
                                            style: const TextStyle(color: Colors.white),
                                          ),
                                          Text(
                                            _formatDuration(value.duration),
                                            style: const TextStyle(color: Colors.white),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // بټنونه
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  iconSize: 36,
                                  color: Colors.white,
                                  onPressed: () => _seekRelative(-10),
                                  icon: const Icon(Icons.replay_10),
                                ),
                                const SizedBox(width: 24),
                                IconButton(
                                  iconSize: 64,
                                  color: Colors.deepPurpleAccent,
                                  onPressed: _togglePlayPause,
                                  icon: Icon(
                                    _isPlaying
                                        ? Icons.pause_circle_filled
                                        : Icons.play_circle_filled,
                                  ),
                                ),
                                const SizedBox(width: 24),
                                IconButton(
                                  iconSize: 36,
                                  color: Colors.white,
                                  onPressed: () => _seekRelative(10),
                                  icon: const Icon(Icons.forward_10),
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }

  String _formatDuration(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }
}
