// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_anime/services/anime_cache_service.dart';

import 'package:mobile_anime/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    final cacheService = AnimeCacheService();
    await cacheService.init();
    
    await tester.pumpWidget(MyApp(cacheService: cacheService));
    
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Browse'), findsOneWidget);
  });
}
