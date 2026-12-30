import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/providers/history_provider.dart';
import '../../../../core/providers/audio_provider.dart';
import '../../../../core/presentation/utils/responsive_helper.dart';

class RecentlyPlayedSection extends StatelessWidget {
  const RecentlyPlayedSection({super.key});

  @override
  Widget build(BuildContext context) {
    final hPadding = ResponsiveHelper.contentHorizontalPadding(context);

    return Consumer<HistoryProvider>(
      builder: (context, historyProvider, child) {
        final items = historyProvider.recentlyPlayed;

        if (items.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 12.0),
              child: const Text(
                'Recently Played',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(
              height: 140,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: hPadding),
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final song = items[index];
                  return _RecentlyPlayedItem(
                    songName: song.name,
                    imageUrl: song.bestImageUrl,
                    onTap: () {
                      Provider.of<AudioProvider>(context, listen: false)
                          .playQueue(items, initialIndex: index);
                      if (!ResponsiveHelper.isWide(context)) {
                        context.push('/playing');
                      }
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RecentlyPlayedItem extends StatefulWidget {
  final String songName;
  final String imageUrl;
  final VoidCallback onTap;

  const _RecentlyPlayedItem({
    required this.songName,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  State<_RecentlyPlayedItem> createState() => _RecentlyPlayedItemState();
}

class _RecentlyPlayedItemState extends State<_RecentlyPlayedItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 96,
          margin: const EdgeInsets.only(right: 14.0),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _isHovered ? const Color(0xFF1ED760) : Colors.transparent,
                    width: 2,
                  ),
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(
                      widget.imageUrl.isNotEmpty
                          ? widget.imageUrl
                          : 'https://via.placeholder.com/80',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
                child: _isHovered
                    ? Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.4),
                        ),
                        child: const Icon(Icons.play_arrow, color: Color(0xFF1ED760), size: 30),
                      )
                    : null,
              ),
              const SizedBox(height: 10),
              Text(
                widget.songName,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: _isHovered ? FontWeight.bold : FontWeight.normal,
                  color: _isHovered ? const Color(0xFF1ED760) : Colors.white,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
