import 'package:equatable/equatable.dart';

class Episode extends Equatable {
  final String id;
  final String title;
  final String? thumbnail;
  final List<VideoPlayer> players;

  const Episode({
    required this.id,
    required this.title,
    this.thumbnail,
    this.players = const [],
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      thumbnail: json['thumbnail'],
      players: (json['player'] as List<dynamic>?)
              ?.map((e) => VideoPlayer.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [id, title, thumbnail];
}

class VideoPlayer extends Equatable {
  final String title;
  final String? type;
  final String? embed;
  final bool isMp4;
  final String? quality;
  final String? provider;

  const VideoPlayer({
    required this.title,
    this.type,
    this.embed,
    this.isMp4 = false,
    this.quality,
    this.provider,
  });

  factory VideoPlayer.fromJson(Map<String, dynamic> json) {
    return VideoPlayer(
      title: json['title'] ?? '',
      type: json['type'],
      embed: json['embed'],
      isMp4: json['isMp4'] ?? false,
      quality: json['quality'],
      provider: json['provider'],
    );
  }

  @override
  List<Object?> get props => [title, embed, quality];
}
