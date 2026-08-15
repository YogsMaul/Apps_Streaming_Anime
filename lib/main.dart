import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anime/blocs/home/home_bloc.dart';
import 'package:mobile_anime/blocs/search/search_bloc.dart';
import 'package:mobile_anime/screens/main_navigation_screen.dart';
import 'package:mobile_anime/screens/search_screen.dart';
import 'package:mobile_anime/screens/anime_detail_screen.dart';
import 'package:mobile_anime/screens/video_player_screen.dart';
import 'package:mobile_anime/services/samehadaku_api.dart';
import 'package:mobile_anime/services/anime_cache_service.dart';
import 'package:mobile_anime/utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final cacheService = AnimeCacheService();
  await cacheService.init();
  
  runApp(MyApp(cacheService: cacheService));
}

class MyApp extends StatelessWidget {
  final AnimeCacheService cacheService;
  
  const MyApp({super.key, required this.cacheService});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: SamehadakuApi()),
        RepositoryProvider.value(value: cacheService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => HomeBloc(
              api: RepositoryProvider.of<SamehadakuApi>(context),
            ),
          ),
          BlocProvider(
            create: (context) => SearchBloc(
              api: RepositoryProvider.of<SamehadakuApi>(context),
              cacheService: RepositoryProvider.of<AnimeCacheService>(context),
            ),
          ),
        ],
        child: MaterialApp(
          title: 'AnimeStream',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: ThemeMode.system,
          home: const MainNavigationScreen(),
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/search':
                return MaterialPageRoute(
                  builder: (context) => const SearchScreen(),
                );
              case '/detail':
                final id = settings.arguments is String 
                    ? int.parse(settings.arguments as String)
                    : settings.arguments as int;
                return MaterialPageRoute(
                  builder: (context) => AnimeDetailScreen(animeId: id),
                );
              case '/player':
                final episodeId = settings.arguments is String
                    ? int.parse(settings.arguments as String)
                    : settings.arguments as int;
                return MaterialPageRoute(
                  builder: (context) => VideoPlayerScreen(episodeId: episodeId),
                );
              default:
                return MaterialPageRoute(
                  builder: (context) => const MainNavigationScreen(),
                );
            }
          },
        ),
      ),
    );
  }
}
