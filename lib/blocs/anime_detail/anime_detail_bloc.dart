import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anime/services/samehadaku_api.dart';
import 'anime_detail_event.dart';
import 'anime_detail_state.dart';

class AnimeDetailBloc extends Bloc<AnimeDetailEvent, AnimeDetailState> {
  final SamehadakuApi api;

  AnimeDetailBloc({required this.api}) : super(AnimeDetailInitial()) {
    on<LoadAnimeDetail>(_onLoadAnimeDetail);
  }

  Future<void> _onLoadAnimeDetail(LoadAnimeDetail event, Emitter<AnimeDetailState> emit) async {
    // ignore: avoid_print
    print('🔍 Loading anime detail for ID: ${event.id}');
    emit(AnimeDetailLoading());
    try {
      final response = await api.animeById(event.id);
      // ignore: avoid_print
      print('✅ Raw API Response type: ${response.runtimeType}');
      
      // API returns a List, get first item
      final anime = response is List && response.isNotEmpty 
          ? response[0] as Map<String, dynamic>
          : response as Map<String, dynamic>;
      
      // ignore: avoid_print
      print('📺 Title: ${anime['title']}');
      // ignore: avoid_print
      print('📊 Anime data keys: ${anime.keys.toList()}');
      emit(AnimeDetailLoaded(anime));
    } catch (e, stackTrace) {
      // ignore: avoid_print
      print('❌ Error loading anime detail: $e');
      // ignore: avoid_print
      print('Stack trace: $stackTrace');
      emit(AnimeDetailError(e.toString()));
    }
  }
}
