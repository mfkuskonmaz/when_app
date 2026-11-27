import 'package:go_router/go_router.dart';

import '../features/subscriptions/domain/subscription.dart';
import '../features/subscriptions/presentation/home_page.dart';
import '../features/subscriptions/presentation/subscription_form_page.dart';
import '../features/calendar/presentation/calendar_page.dart';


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
  ],
);

