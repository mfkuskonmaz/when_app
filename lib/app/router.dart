import 'package:go_router/go_router.dart';

import '../features/subscriptions/domain/subscription.dart';
import '../features/subscriptions/presentation/home_page.dart';
import '../features/subscriptions/presentation/subscription_form_page.dart';
import '../features/calendar/presentation/calendar_page.dart';
import '../features/stats/presentation/stats_page.dart';
import '../features/settings/presentation/settings_page.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/form',
      builder: (context, state) => SubscriptionFormPage(
        subscription: state.extra as Subscription?,
      ),
    ),
    GoRoute(
      path: '/calendar',
      builder: (context, state) => const CalendarPage(),
    ),
    GoRoute(path: '/stats',
        builder: (context, state) => const StatsPage()
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],

    // go_router hangi adresin hangi ekranı açacağını bu listeden öğreniyor.
  // Rotayı eklemeden context.push('/stats') çağırırsak uygulama "sayfa bulunamadı" hatası verir.
);

