import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anime/services/samehadaku_api.dart';
import 'package:mobile_anime/services/anime_cache_service.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SamehadakuApi api;
  final AnimeCacheService cacheService;

  SearchBloc({required this.api, required this.cacheService}) : super(SearchInitial()) {
    on<SearchAnime>(_onSearchAnime);
    on<ClearSearch>(_onClearSearch);
  }

  Future<void> _onSearchAnime(SearchAnime event, Emitter<SearchState> emit) async {
    if (event.keyword.isEmpty) {
      emit(SearchInitial());
      return;
    }

    emit(SearchLoading());
    try {
      // ignore: avoid_print
      print('🔍 Searching from Hive: ${event.keyword}');
      
      final results = cacheService.searchAnime(event.keyword);
      
      // ignore: avoid_print
      print('✅ Found ${results.length} results from ${cacheService.count} cached anime');
      
      emit(SearchLoaded(results));
    } catch (e) {
      // ignore: avoid_print
      print('❌ Search error: $e');
      emit(SearchError(e.toString()));
    }
  }

  void _onClearSearch(ClearSearch event, Emitter<SearchState> emit) {
    emit(SearchInitial());
  }
}
