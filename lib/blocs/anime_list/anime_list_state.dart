abstract class AnimeListState {}

class AnimeListInitial extends AnimeListState {}

class AnimeListLoading extends AnimeListState {}

class AnimeListLoaded extends AnimeListState {
  final List<Map<String, dynamic>> animeList;
  final bool hasMore;
  final bool isLoadingMore;

  AnimeListLoaded({
    required this.animeList,
    this.hasMore = true,
    this.isLoadingMore = false,
  });

  AnimeListLoaded copyWith({
    List<Map<String, dynamic>>? animeList,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return AnimeListLoaded(
      animeList: animeList ?? this.animeList,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class AnimeListError extends AnimeListState {
  final String message;

  AnimeListError(this.message);
}
