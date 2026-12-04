import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';

class SmartParkingApp extends ConsumerWidget {
  const SmartParkingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Smart Parking System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(context),
      routerConfig: router,
    );
  }
}
