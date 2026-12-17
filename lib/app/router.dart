import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/subscriptions/domain/service_templates.dart';
import '../features/subscriptions/domain/subscription.dart';
import '../features/subscriptions/presentation/home_page.dart';
import '../features/subscriptions/presentation/subscription_form_page.dart';
import '../features/calendar/presentation/calendar_page.dart';
import '../features/stats/presentation/stats_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/statement_import/presentation/statement_import_page.dart';
import 'app_shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

// go_router hangi adresin hangi ekranı açacağını bu listeden öğreniyor.
// Dört sekme alt menülü shell içinde, form ise shell'in üstünde açılır.
final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/calendar',
              builder: (context, state) => const CalendarPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/stats',
              builder: (context, state) => const StatsPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/form',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra;
        return SubscriptionFormPage(
          subscription: extra is Subscription ? extra : null,
          template: extra is ServiceTemplate ? extra : null,
        );
      },
    ),
    GoRoute(
      path: '/statement-import',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => const StatementImportPage(),
    ),
  ],
);
