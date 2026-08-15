import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anime/blocs/home/home_bloc.dart';
import 'package:mobile_anime/blocs/home/home_event.dart';
import 'package:mobile_anime/blocs/home/home_state.dart';
import 'package:mobile_anime/widgets/anime_card.dart';
import 'package:mobile_anime/widgets/section_header.dart';
import 'package:mobile_anime/utils/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(LoadHomeData());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? AppTheme.darkBorder : AppTheme.border,
                  width: 3,
                ),
              ),
              child: const Icon(Icons.play_circle_filled, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Text('AnimeStream'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.pushNamed(context, '/search');
            },
          ),
        ],
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is HomeError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppTheme.error),
                  const SizedBox(height: 16),
                  Text(
                    'Oops! Something went wrong',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(state.message),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<HomeBloc>().add(LoadHomeData());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is HomeLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<HomeBloc>().add(RefreshHomeData());
              },
              child: ListView(
                children: [
                  const SizedBox(height: 16),
                  _buildSection(
                    context,
                    'Latest Episodes',
                    state.latest,
                  ),
                  _buildSection(
                    context,
                    'Ongoing Anime',
                    state.ongoing,
                  ),
                  _buildSection(
                    context,
                    'Popular',
                    state.popular,
                  ),
                  _buildSection(
                    context,
                    'Recommendations',
                    state.recommendations,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<dynamic> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length > 10 ? 10 : items.length,
            itemBuilder: (context, index) {
              final anime = items[index];
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SizedBox(
                  width: 160,
                  child: AnimeCard(
                    title: anime['title'] ?? '',
                    imageUrl: anime['img'],
                    score: anime['score'],
                    type: anime['type'],
                    latestEpisode: anime['latest_episode']?['episode'],
                    onTap: () {
                      final id = _extractId(anime);
                      if (id != null) {
                        Navigator.pushNamed(
                          context,
                          '/detail',
                          arguments: id,
                        );
                      }
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String? _extractId(Map<dynamic, dynamic> anime) {
    // Try multiple sources for ID
    String url = '';
    
    // Check data array first (for latest/ongoing)
    if (anime['data'] != null && anime['data'] is List && (anime['data'] as List).isNotEmpty) {
      url = anime['data'][0]['url'] ?? '';
    }
    
    // Fallback to direct url (for popular/recommendations)
    if (url.isEmpty && anime['url'] != null) {
      url = anime['url'];
    }
    
    // Extract ID from URL
    if (url.isNotEmpty) {
      final regex = RegExp(r'id=(\d+)');
      final match = regex.firstMatch(url);
      final id = match?.group(1);
      
      // Debug
      if (id == null) {
        // ignore: avoid_print
        print('⚠️ Failed to extract ID from: $url');
      }
      
      return id;
    }
    
    // ignore: avoid_print
    print('⚠️ No URL found in anime data: ${anime['title']}');
    return null;
  }
}
