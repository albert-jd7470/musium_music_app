import 'package:flutter/material.dart';
import 'package:musium_music_app/core/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../utils/responsive_helper.dart';

class MainHeader extends StatelessWidget {
  final String title;

  const MainHeader({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final hPadding = ResponsiveHelper.contentHorizontalPadding(context);

    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.userModel;
        final avatarId = user?.avatarId ?? 'avatar-1.png';
        final avatarPath = 'assets/avatar/$avatarId';

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1ED760).withValues(alpha: 0.15),
                ),
                child: const Icon(
                  Icons.music_note,
                  color: Color(0xFF1ED760),
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MUSIUM',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1ED760),
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.notifications_none, color: Colors.white70),
                onPressed: () {},
              ),
              const SizedBox(width: 8.0),
              GestureDetector(
                onTap: () {
                  context.go('/profile');
                },
                child: CircleAvatar(
                  radius: 18,
                  backgroundImage: AssetImage(avatarPath),
                  backgroundColor: Colors.grey[800],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
