import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/add_memory/add_memory_screen.dart';
import '../../features/add_memory/location_picker_screen.dart';
import '../../features/memory_detail/memory_detail_screen.dart';
import '../../features/map/memories_map_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../providers/settings_provider.dart';

class AppRoutes {
  static const onboarding = '/onboarding';
  static const home = '/';
  static const addMemory = '/add';
  static const editMemory = '/edit/:id';
  static const memoryDetail = '/memory/:id';
  static const locationPicker = '/location';
  static const memoriesMap = '/map';
  static const settings = '/settings';
}

final routerProvider = Provider<GoRouter>((ref) {
  final settings = ref.watch(settingsProvider);

  return GoRouter(
    initialLocation: settings.onboarded ? AppRoutes.home : AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.addMemory,
        builder: (context, state) => const AddMemoryScreen(),
      ),
      GoRoute(
        path: '/edit/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AddMemoryScreen(editId: id);
        },
      ),
      GoRoute(
        path: '/memory/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return MemoryDetailScreen(memoryId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.locationPicker,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return LocationPickerScreen(
            initialLat: extra?['lat'] as double?,
            initialLng: extra?['lng'] as double?,
            initialName: extra?['name'] as String?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.memoriesMap,
        builder: (context, state) => const MemoriesMapScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
});
