import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:musium_music_app/core/presentation/widgets/mini_player.dart';
import '../../../../features/home_screen/presentation/widgets/custom_bottom_nav_bar.dart';
import '../../services/app_update_service.dart';
import '../utils/responsive_helper.dart';
import '../widgets/web/web_bottom_player.dart';
import '../widgets/web/web_sidebar.dart';

class MainLayout extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainLayout({super.key, required this.navigationShell});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AppUpdateService.checkAndPrompt(
          context,
          silentIfUpToDate: true,
          isAutoCheck: true,
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      AppUpdateService.checkAndPrompt(
        context,
        silentIfUpToDate: true,
        isAutoCheck: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final navigationShell = widget.navigationShell;
    final isWide = ResponsiveHelper.isWide(context);

    if (isWide) {
      return Scaffold(
        backgroundColor: const Color(0xFF121212),
        body: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  WebSidebar(navigationShell: navigationShell),
                  Expanded(
                    child: Container(
                      color: const Color(0xFF121212),
                      child: navigationShell,
                    ),
                  ),
                ],
              ),
            ),
            const WebBottomPlayer(),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Stack(
        children: [
          // The current screen
          navigationShell,
          // The persistent bottom navigation bar and mini player
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const MiniPlayer(),
                CustomBottomNavBar(
                  currentIndex: navigationShell.currentIndex,
                  onTap: (index) {
                    navigationShell.goBranch(
                      index,
                      initialLocation: index == navigationShell.currentIndex,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
