import 'dart:convert';
import 'package:http/http.dart' as http;

class SamehadakuApi {
  static const String baseUrl = "https://v2.samehadaku.how/wp-json/apk";

  Future<dynamic> get(String endpoint) async {
    final response = await http.get(Uri.parse("$baseUrl$endpoint"));

    if (response.statusCode != 200) {
      throw Exception("HTTP ${response.statusCode}");
    }

    return jsonDecode(response.body);
  }

  Future<String> getRaw(String endpoint) async {
    final response = await http.get(Uri.parse("$baseUrl$endpoint"));
    return response.body;
  }

  String? extractIframeSrc(String html) {
    final regex = RegExp(r'src="([^"]+)"');
    final match = regex.firstMatch(html);
    return match?.group(1);
  }

  String? extractAnimeId(String url) {
    final regex = RegExp(r'id=(\d+)');
    final match = regex.firstMatch(url);
    return match?.group(1);
  }

  List<Map<String, dynamic>> normalizePlayers(List players) {
    return players.map((player) {
      final src = extractIframeSrc(player["url"]);

      return {
        "title": player["title"],
        "type": player["type"],
        "embed": src,
        "isMp4": src?.contains(".mp4") ?? false,
        "quality": RegExp(r'\d+p').firstMatch(player["title"])?.group(0),
        "provider": player["title"].split(" ").first
      };
    }).toList();
  }

  Map<String, dynamic> cleanAnime(Map anime) {
    return {
      "id": extractAnimeId(anime["data"]?[0]?["url"] ?? anime["url"] ?? ""),
      "title": anime["title"],
      "type": anime["type"],
      "score": anime["score"],
      "status": anime["status"],
      "duration": anime["duration"],
      "released": anime["released"],
      "synopsis": anime["synopsis"],
      "img": anime["img"],
      "cover": anime["cover"],
      "genres": (anime["genre"] as List?)?.map((x) => x["name"]).toList() ?? [],
      "seasons": (anime["season"] as List?)?.map((x) => x["name"]).toList() ?? [],
      "latestEpisode": anime["latest_episode"]?["episode"]
    };
  }

  Future<dynamic> anime() async {
    return await get("/anime");
  }

  Future<dynamic> animeById(int id) async {
    return await get("/anime?id=$id");
  }

  Future<dynamic> latest([int page = 1]) async {
    return await get("/latest?paged=$page");
  }

  Future<dynamic> latest2() async {
    return await get("/latest2");
  }

  Future<dynamic> latest3() async {
    return await get("/latest3");
  }

  Future<dynamic> ongoing() async {
    return await get("/ongoing");
  }

  Future<dynamic> popular() async {
    return await get("/populer");
  }

  Future<dynamic> topAnime() async {
    return await get("/topanime");
  }

  Future<dynamic> recommendations() async {
    return await get("/rekomendasi");
  }

  Future<dynamic> schedule() async {
    return await get("/schedule");
  }

  Future<dynamic> list() async {
    return await get("/list");
  }

  Future<dynamic> search(String keyword) async {
    return await get("/search?keyword=$keyword");
  }

  Future<dynamic> filter(String query) async {
    return await get("/filter$query");
  }

  Future<dynamic> batch() async {
    return await get("/batch");
  }

  Future<dynamic> term() async {
    return await get("/term");
  }

  Future<dynamic> season([String? val]) async {
    if (val == null) {
      return await get("/pilihanmusim");
    }
    return await get("/pilihanmusim?val=$val");
  }

  Future<dynamic> episode(int id) async {
    return await get("/episode?id=$id");
  }

  Future<String> typeRaw() async {
    return await getRaw("/type");
  }

  Future<List<Map<String, dynamic>>> animePlayers(int index) async {
    final animeData = await anime();
    final players = animeData[index]["data"][0]["player"] ?? [];
    return normalizePlayers(players);
  }

  Future<List<Map<String, dynamic>>> episodePlayers(int id) async {
    final ep = await episode(id);
    final players = ep["player"] ?? [];
    return normalizePlayers(players);
  }

  Future<List<Map<String, dynamic>>> directMp4(int index) async {
    final players = await animePlayers(index);
    return players.where((x) => x["isMp4"] == true).toList();
  }

  Future<List<Map<String, dynamic>>> directEpisodeMp4(int id) async {
    final players = await episodePlayers(id);
    return players.where((x) => x["isMp4"] == true).toList();
  }
}
