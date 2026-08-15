import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:mobile_anime/services/samehadaku_api.dart';
import 'package:mobile_anime/utils/theme.dart';

class VideoPlayerScreen extends StatefulWidget {
  final int episodeId;

  const VideoPlayerScreen({super.key, required this.episodeId});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  final SamehadakuApi _api = SamehadakuApi();
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  WebViewController? _webViewController;
  List<Map<String, dynamic>> _players = [];
  bool _isLoading = true;
  String? _error;
  int _selectedPlayerIndex = 0;
  bool _isWebViewPlayer = false;

  @override
  void initState() {
    super.initState();
    _loadPlayers();
  }

  Future<void> _loadPlayers() async {
    try {
      final players = await _api.episodePlayers(widget.episodeId);
      // ignore: avoid_print
      print('🎬 Total players found: ${players.length}');
      for (var i = 0; i < players.length; i++) {
        // ignore: avoid_print
        print('Player $i: ${players[i]['title']} - isMp4: ${players[i]['isMp4']} - embed: ${players[i]['embed']}');
      }
      setState(() {
        _players = players;
        _isLoading = false;
      });

      if (_players.isNotEmpty) {
        // Skip VIP FULLHD (index 0) - usually restricted
        // Find first MP4 player that's not index 0
        final mp4Index = _players.indexWhere((p) => p['isMp4'] == true && _players.indexOf(p) != 0);
        final initialIndex = mp4Index != -1 ? mp4Index : (_players.length > 1 ? 1 : 0);
        // ignore: avoid_print
        print('🎯 Auto-selecting player $initialIndex (${_players[initialIndex]['title']})');
        _initializePlayer(initialIndex);
      }
    } catch (e) {
      // ignore: avoid_print
      print('❌ Error loading players: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _initializePlayer(int index) async {
    if (index >= _players.length) return;

    final player = _players[index];
    final embedUrl = player['embed'];

    // ignore: avoid_print
    print('🎬 Initializing player $index: ${player['title']}');
    // ignore: avoid_print
    print('isMp4: ${player['isMp4']}, embed: $embedUrl');

    if (embedUrl == null) return;

    // Dispose previous controllers safely
    _videoPlayerController?.dispose();
    _videoPlayerController = null;
    
    _chewieController?.dispose();
    _chewieController = null;
    
    _webViewController = null;

    if (player['isMp4'] == true) {
      // ignore: avoid_print
      print('▶️ Playing MP4 video: $embedUrl');
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(embedUrl),
      );

      await _videoPlayerController!.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        aspectRatio: 16 / 9,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        deviceOrientationsAfterFullScreen: [
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ],
        deviceOrientationsOnEnterFullScreen: [
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ],
        materialProgressColors: ChewieProgressColors(
          playedColor: AppTheme.primary,
          handleColor: AppTheme.secondary,
          backgroundColor: Colors.grey,
          bufferedColor: Colors.grey[300]!,
        ),
      );

      setState(() {
        _selectedPlayerIndex = index;
        _isWebViewPlayer = false;
      });
    } else {
      // ignore: avoid_print
      print('🌐 Loading WebView player: $embedUrl');
      
      _webViewController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black)
        ..loadRequest(Uri.parse(embedUrl));

      setState(() {
        _selectedPlayerIndex = index;
        _isWebViewPlayer = true;
      });
    }
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.border;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Player'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: AppTheme.error),
                      const SizedBox(height: 16),
                      Text(_error!),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Go Back'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    if (_chewieController != null && !_isWebViewPlayer)
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Chewie(controller: _chewieController!),
                      )
                    else if (_isWebViewPlayer && _webViewController != null)
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: WebViewWidget(controller: _webViewController!),
                      )
                    else
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Container(
                          color: Colors.black,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          const Text(
                            'Select Quality / Server',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._players.asMap().entries.map((entry) {
                            final index = entry.key;
                            final player = entry.value;
                            final isSelected = index == _selectedPlayerIndex;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primary
                                    : Theme.of(context).cardTheme.color,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? AppTheme.primary : borderColor,
                                  width: 3,
                                ),
                                boxShadow: isDark ? null : AppTheme.brutalShadowSmall,
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? Colors.white : AppTheme.secondary,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: borderColor, width: 2),
                                  ),
                                  child: Icon(
                                    player['isMp4'] ? Icons.video_file : Icons.play_circle,
                                    color: isSelected ? AppTheme.primary : Colors.white,
                                  ),
                                ),
                                title: Text(
                                  player['title'] ?? 'Unknown',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : null,
                                  ),
                                ),
                                subtitle: Text(
                                  '${player['provider'] ?? ''} ${player['quality'] ?? ''}',
                                  style: TextStyle(
                                    color: isSelected ? Colors.white70 : null,
                                  ),
                                ),
                                trailing: Icon(
                                  isSelected ? Icons.check_circle : Icons.chevron_right,
                                  color: isSelected ? Colors.white : null,
                                ),
                                onTap: () => _initializePlayer(index),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
