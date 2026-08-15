import 'package:equatable/equatable.dart';

class Anime extends Equatable {
  final String? id;
  final String title;
  final String? type;
  final String? score;
  final String? status;
  final String? duration;
  final String? released;
  final String? synopsis;
  final String? img;
  final String? cover;
  final List<String> genres;
  final List<String> seasons;
  final String? latestEpisode;

  const Anime({
    this.id,
    required this.title,
    this.type,
    this.score,
    this.status,
    this.duration,
    this.released,
    this.synopsis,
    this.img,
    this.cover,
    this.genres = const [],
    this.seasons = const [],
    this.latestEpisode,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    return Anime(
      id: json['id']?.toString(),
      title: json['title'] ?? '',
      type: json['type'],
      score: json['score'],
      status: json['status'],
      duration: json['duration'],
      released: json['released'],
      synopsis: json['synopsis'],
      img: json['img'],
      cover: json['cover'],
      genres: (json['genres'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      seasons: (json['seasons'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      latestEpisode: json['latestEpisode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'score': score,
      'status': status,
      'duration': duration,
      'released': released,
      'synopsis': synopsis,
      'img': img,
      'cover': cover,
      'genres': genres,
      'seasons': seasons,
      'latestEpisode': latestEpisode,
    };
  }

  @override
  List<Object?> get props => [id, title, type, score, status, img];
}
