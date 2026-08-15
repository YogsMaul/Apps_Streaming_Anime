import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anime/services/samehadaku_api.dart';
import 'package:mobile_anime/services/anime_cache_service.dart';
import 'anime_list_event.dart';
import 'anime_list_state.dart';

class AnimeListBloc extends Bloc<AnimeListEvent, AnimeListState> {
  final SamehadakuApi api;
  final AnimeCacheService cacheService;
  int _currentPage = 1;

  AnimeListBloc({required this.api, required this.cacheService}) : super(AnimeListInitial()) {
    on<LoadAnimeList>(_onLoadAnimeList);
    on<LoadMoreAnime>(_onLoadMoreAnime);
    on<RefreshAnimeList>(_onRefreshAnimeList);
  }

  Future<void> _onLoadAnimeList(
    LoadAnimeList event,
    Emitter<AnimeListState> emit,
  ) async {
    emit(AnimeListLoading());
    try {
      // ignore: avoid_print
      print('📦 Fetching page 1 from /latest...');
      
      _currentPage = 1;
      final response = await api.latest(_currentPage);
      
      final List<Map<String, dynamic>> animeList = [];
      String? firstAnimeId;
      
      if (response is List) {
        // ignore: avoid_print
        print('📦 Total items from page 1: ${response.length}');
        
        for (var i = 0; i < response.length; i++) {
          final item = response[i];
          final id = api.extractAnimeId(item['url'] ?? '');
          
          if (id == null || id.isEmpty) continue;
          
          // Track first anime ID
          if (i == 0) {
            firstAnimeId = id;
          }
          
          final animeData = {
            'id': id,
            'title': item['title'] ?? '',
            'img': item['img'] ?? '',
            'type': item['type'] ?? '',
            'score': item['score'] ?? '',
            'status': item['status'] ?? '',
            'latestEpisode': item['data']?['episode'] ?? '',
          };
          
          animeList.add(animeData);
        }
      }

      // ignore: avoid_print
      print('✅ Total anime loaded: ${animeList.length}');
      
      // Check for new anime
      final cachedLatestId = cacheService.getLatestAnimeId();
      
      if (cachedLatestId == null) {
        // First time, save all
        // ignore: avoid_print
        print('🆕 First time loading, saving all anime...');
        await cacheService.saveAnimeList(animeList);
        if (firstAnimeId != null) {
          await cacheService.setLatestAnimeId(firstAnimeId);
        }
      } else if (firstAnimeId != null && firstAnimeId != cachedLatestId) {
        // New anime detected!
        // ignore: avoid_print
        print('🔥 New anime detected! Latest: $firstAnimeId, Cached: $cachedLatestId');
        
        // Save only new anime (until we hit cached ID)
        final newAnime = <Map<String, dynamic>>[];
        for (var anime in animeList) {
          if (anime['id'] == cachedLatestId) break;
          if (!cacheService.hasAnime(anime['id'])) {
            newAnime.add(anime);
          }
        }
        
        // ignore: avoid_print
        print('💾 Saving ${newAnime.length} new anime...');
        await cacheService.saveAnimeList(newAnime);
        await cacheService.setLatestAnimeId(firstAnimeId);
      } else {
        // No new anime, but still save to update existing
        // ignore: avoid_print
        print('✅ No new anime, cache is up to date');
        await cacheService.saveAnimeList(animeList);
      }
      
      // ignore: avoid_print
      print('💾 Total cached: ${cacheService.count}');
      
      final hasMore = animeList.isNotEmpty;
      
      emit(AnimeListLoaded(
        animeList: animeList,
        hasMore: hasMore,
      ));
    } catch (e) {
      // ignore: avoid_print
      print('❌ Error loading anime list: $e');
      emit(AnimeListError(e.toString()));
    }
  }

  Future<void> _onLoadMoreAnime(
    LoadMoreAnime event,
    Emitter<AnimeListState> emit,
  ) async {
    if (state is! AnimeListLoaded) return;
    
    final currentState = state as AnimeListLoaded;
    if (!currentState.hasMore || currentState.isLoadingMore) return;

    // ignore: avoid_print
    print('📥 Loading more anime... Current page: $_currentPage');

    emit(currentState.copyWith(isLoadingMore: true));

    try {
      _currentPage++;
      // ignore: avoid_print
      print('📄 Fetching page $_currentPage...');
      
      final response = await api.latest(_currentPage);
      final List<Map<String, dynamic>> newAnimeList = [];
      
      if (response is List) {
        // ignore: avoid_print
        print('📦 Got ${response.length} items from page $_currentPage');
        
        for (var item in response) {
          final id = api.extractAnimeId(item['url'] ?? '');
          
          if (id == null || id.isEmpty) continue;
          
          newAnimeList.add({
            'id': id,
            'title': item['title'] ?? '',
            'img': item['img'] ?? '',
            'type': item['type'] ?? '',
            'score': item['score'] ?? '',
            'status': item['status'] ?? '',
            'latestEpisode': item['data']?['episode'] ?? '',
          });
        }
      }
      
      // ignore: avoid_print
      print('✅ Loaded ${newAnimeList.length} new items');
      
      // Save new items to Hive cache
      await cacheService.saveAnimeList(newAnimeList);
      // ignore: avoid_print
      print('💾 Saved to cache. Total cached: ${cacheService.count}');

      final updatedList = [...currentState.animeList, ...newAnimeList];
      // Has more if we got items from this page
      final hasMore = newAnimeList.isNotEmpty;
      
      // ignore: avoid_print
      print('📊 Total items now: ${updatedList.length}, hasMore: $hasMore');

      emit(AnimeListLoaded(
        animeList: updatedList,
        hasMore: hasMore,
        isLoadingMore: false,
      ));
    } catch (e) {
      // ignore: avoid_print
      print('❌ Error loading more: $e');
      emit(currentState.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onRefreshAnimeList(
    RefreshAnimeList event,
    Emitter<AnimeListState> emit,
  ) async {
    _currentPage = 0;
    add(LoadAnimeList());
  }
}
