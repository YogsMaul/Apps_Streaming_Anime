import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_anime/blocs/anime_list/anime_list_bloc.dart';
import 'package:mobile_anime/blocs/anime_list/anime_list_event.dart';
import 'package:mobile_anime/screens/home_screen.dart';
import 'package:mobile_anime/screens/browse_screen.dart';
import 'package:mobile_anime/services/samehadaku_api.dart';
import 'package:mobile_anime/services/anime_cache_service.dart';
import 'package:mobile_anime/utils/theme.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.border;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const HomeScreen(),
          BlocProvider(
            create: (context) => AnimeListBloc(
              api: RepositoryProvider.of<SamehadakuApi>(context),
              cacheService: RepositoryProvider.of<AnimeCacheService>(context),
            )..add(LoadAnimeList()),
            child: const BrowseScreen(),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: borderColor, width: 3),
          ),
          boxShadow: isDark ? null : [
            BoxShadow(
              color: Colors.black,
              offset: const Offset(0, -4),
              blurRadius: 0,
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: Colors.grey,
          selectedFontSize: 14,
          unselectedFontSize: 12,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view),
              label: 'Browse',
            ),
          ],
        ),
      ),
    );
  }
}
