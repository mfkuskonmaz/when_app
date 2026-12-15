import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_nav_bar.dart';

/// Alt menüyü taşıyan iskelet. Sekme sayfaları [navigationShell] içinde durur.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
