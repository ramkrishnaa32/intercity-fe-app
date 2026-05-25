import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:intercity/screens/splash_screen.dart';

GoRouter _testRouter() => GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
    ]);

void main() {
  testWidgets('splash screen renders title', (tester) async {
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp.router(routerConfig: _testRouter()),
    ));
    expect(find.text('InterCity'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
