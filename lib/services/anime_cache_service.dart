import 'package:hive_flutter/hive_flutter.dart';

class AnimeCacheService {
  static const String _boxName = 'anime_cache';
  static const String _metaBoxName = 'cache_meta';
  
  late Box<Map> _box;
  late Box _metaBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<Map>(_boxName);
    _metaBox = await Hive.openBox(_metaBoxName);
  }

  String? getLatestAnimeId() {
    return _metaBox.get('latest_anime_id') as String?;
  }

  Future<void> setLatestAnimeId(String id) async {
    await _metaBox.put('latest_anime_id', id);
  }

  bool hasAnime(String id) {
    return _box.containsKey(id);
  }

  Future<void> saveAnime(Map<String, dynamic> anime) async {
    final id = anime['id']?.toString() ?? anime['url']?.toString() ?? '';
    if (id.isNotEmpty) {
      await _box.put(id, anime);
    }
  }

  Future<void> saveAnimeList(List<dynamic> animeList) async {
    for (var anime in animeList) {
      if (anime is Map<String, dynamic>) {
        await saveAnime(anime);
      }
    }
  }

  List<Map<String, dynamic>> searchAnime(String keyword) {
    final lowerKeyword = keyword.toLowerCase();
    
    // Normalize keyword - remove special chars and extra spaces
    final normalizedKeyword = lowerKeyword
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    
    // Split into words for multi-word search
    final keywordWords = normalizedKeyword.split(' ');
    
    return _box.values
        .where((anime) {
          final title = (anime['title'] ?? '').toString().toLowerCase();
          
          // Normalize title - remove special chars
          final normalizedTitle = title
              .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
              .replaceAll(RegExp(r'\s+'), ' ');
          
          // Check if all keyword words exist in title
          return keywordWords.every((word) => 
            normalizedTitle.contains(word)
          );
        })
        .map((anime) => Map<String, dynamic>.from(anime))
        .toList();
  }

  List<Map<String, dynamic>> getAllAnime() {
    return _box.values
        .map((anime) => Map<String, dynamic>.from(anime))
        .toList();
  }

  int get count => _box.length;

  Future<void> clear() async {
    await _box.clear();
    await _metaBox.clear();
  }
}
