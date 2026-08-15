import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mobile_anime/blocs/anime_detail/anime_detail_bloc.dart';
import 'package:mobile_anime/blocs/anime_detail/anime_detail_event.dart';
import 'package:mobile_anime/blocs/anime_detail/anime_detail_state.dart';
import 'package:mobile_anime/utils/theme.dart';

class AnimeDetailScreen extends StatelessWidget {
  final int animeId;

  const AnimeDetailScreen({super.key, required this.animeId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AnimeDetailBloc(
        api: RepositoryProvider.of(context),
      )..add(LoadAnimeDetail(animeId)),
      child: Scaffold(
        body: BlocBuilder<AnimeDetailBloc, AnimeDetailState>(
          builder: (context, state) {
            if (state is AnimeDetailLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is AnimeDetailError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: AppTheme.error),
                    const SizedBox(height: 16),
                    Text(state.message),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              );
            }

            if (state is AnimeDetailLoaded) {
              return _buildDetail(context, state.anime);
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildDetail(BuildContext context, Map<String, dynamic> anime) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.border;

    // ignore: avoid_print
    print('🎨 Building detail UI');
    // ignore: avoid_print
    print('Title: ${anime['title']}');
    final synopsisText = anime['synopsis']?.toString() ?? '';
    // ignore: avoid_print
    print('Synopsis: ${synopsisText.length > 100 ? synopsisText.substring(0, 100) : synopsisText}...');
    // ignore: avoid_print
    print('Genres: ${anime['genre']}');
    // ignore: avoid_print
    print('Episodes data: ${anime['data']}');

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (anime['cover'] != null)
                  CachedNetworkImage(
                    imageUrl: anime['cover'],
                    fit: BoxFit.cover,
                  ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Theme.of(context).scaffoldBackgroundColor,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 120,
                      height: 180,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor, width: 3),
                        boxShadow: isDark ? null : AppTheme.brutalShadow,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: anime['img'] != null
                            ? CachedNetworkImage(
                                imageUrl: anime['img'],
                                fit: BoxFit.cover,
                              )
                            : Container(color: Colors.grey[300]),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            anime['title'] ?? '',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildInfoChip(context, Icons.star, anime['score'], AppTheme.secondary),
                          const SizedBox(height: 8),
                          _buildInfoChip(context, Icons.tv, anime['type'], AppTheme.primary),
                          const SizedBox(height: 8),
                          _buildInfoChip(context, Icons.info, anime['status'], AppTheme.accent),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (anime['synopsis'] != null) ...[
                  const Text(
                    'Synopsis',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    anime['synopsis'],
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                ],
                if (anime['genre'] != null && (anime['genre'] as List).isNotEmpty) ...[
                  const Text(
                    'Genres',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (anime['genre'] as List).map((genre) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: borderColor, width: 2),
                        ),
                        child: Text(
                          genre['name'] ?? '',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                ],
                if (anime['data'] != null && (anime['data'] as List).isNotEmpty) ...[
                  const Text(
                    'Episodes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...(anime['data'] as List).asMap().entries.map((entry) {
                    final index = entry.key;
                    final episode = entry.value;
                    // Debug print first episode structure
                    if (index == 0) {
                      // ignore: avoid_print
                      print('📺 First episode data: $episode');
                    }
                    return _buildEpisodeCard(context, episode);
                  }),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(BuildContext context, IconData icon, String? text, Color color) {
    if (text == null) return const SizedBox();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.border;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEpisodeCard(BuildContext context, Map<String, dynamic> episode) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.border;

    // Extract episode number and build title
    final episodeNum = episode['episode'];
    final episodeTitle = episodeNum != null 
        ? 'Episode $episodeNum' 
        : (episode['title'] ?? episode['name'] ?? 'Episode');
    
    // Debug episode data
    // ignore: avoid_print
    print('📺 Episode card - title: $episodeTitle, url: ${episode['url']}');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 3),
        boxShadow: isDark ? null : AppTheme.brutalShadowSmall,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: const Icon(Icons.play_arrow, color: Colors.white, size: 32),
        ),
        title: Text(
          episodeTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // ignore: avoid_print
          print('👆 Episode tapped: $episodeTitle');
          final id = _extractEpisodeId(episode['url']);
          // ignore: avoid_print
          print('🎯 Extracted ID: $id');
          if (id != null) {
            // ignore: avoid_print
            print('✅ Navigating to player with ID: $id');
            Navigator.pushNamed(
              context,
              '/player',
              arguments: id,
            );
          } else {
            // ignore: avoid_print
            print('❌ Failed to extract episode ID from: ${episode['url']}');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to load episode')),
            );
          }
        },
      ),
    );
  }

  String? _extractEpisodeId(String? url) {
    if (url == null) return null;
    // ignore: avoid_print
    print('🔗 Extracting episode ID from: $url');
    final regex = RegExp(r'id=(\d+)');
    final match = regex.firstMatch(url);
    final id = match?.group(1);
    // ignore: avoid_print
    print('🎯 Extracted episode ID: $id');
    return id;
  }
}
