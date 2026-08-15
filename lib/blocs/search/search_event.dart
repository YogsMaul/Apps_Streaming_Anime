import 'package:equatable/equatable.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object> get props => [];
}

class SearchAnime extends SearchEvent {
  final String keyword;

  const SearchAnime(this.keyword);

  @override
  List<Object> get props => [keyword];
}

class ClearSearch extends SearchEvent {}
