import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/workout/workout_screen.dart';
import '../features/templates/templates_screen.dart';
import '../features/templates/template_detail_screen.dart';
import '../features/stats/stats_screen.dart';
import '../features/guide/guide_screen.dart';
import '../features/history/history_screen.dart';
import '../features/history/session_detail_screen.dart';
import '../shared/models/workout_session.dart';

part 'router_provider.g.dart';

@Riverpod(keepAlive: true)
GoRouter router(RouterRef ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/workout',
        builder: (context, state) => const WorkoutScreen(),
      ),
      GoRoute(
        path: '/templates',
        builder: (context, state) => const TemplatesScreen(),
      ),
      GoRoute(
        path: '/templates/edit',
        builder: (context, state) {
          final template = state.extra as ExerciseTemplate?;
          return TemplateDetailScreen(template: template);
        },
      ),
      GoRoute(
        path: '/stats',
        builder: (context, state) => const StatsScreen(),
      ),
      GoRoute(
        path: '/guide',
        builder: (context, state) => const GuideScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/history/detail',
        builder: (context, state) {
          final session = state.extra as WorkoutSession;
          return SessionDetailScreen(session: session);
        },
      ),
    ],
  );
}
