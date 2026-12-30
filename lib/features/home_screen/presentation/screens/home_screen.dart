import 'package:flutter/material.dart';
import '../../../../core/presentation/utils/responsive_helper.dart';
import '../widgets/featured_section.dart';
import '../widgets/home_header.dart';
import '../widgets/recently_played_section.dart';
import '../widgets/trending_now_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = ResponsiveHelper.isWide(context);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(bottom: isWide ? 32.0 : 100.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                HomeHeader(),
                SizedBox(height: 12),
                FeaturedSection(),
                SizedBox(height: 16),
                RecentlyPlayedSection(),
                SizedBox(height: 16),
                TrendingNowSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
