import 'package:flutter/material.dart';
import 'package:musium_music_app/features/search_screen/data/models/song_model.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/audio_provider.dart';
import '../../../../core/providers/wishlist_provider.dart';
import '../../../../core/presentation/widgets/custom_network_image.dart';
import '../../../../core/presentation/widgets/add_to_playlist_sheet.dart';
import '../../../../core/presentation/utils/responsive_helper.dart';
import '../providers/trending_provider.dart';

class TrendingNowSection extends StatelessWidget {
  const TrendingNowSection({super.key});

  void _showLanguageSelectionSheet(BuildContext context, TrendingProvider provider) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: const Color(0xFF1E1E24),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    'Select Language',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ...provider.availableLanguages.map((String language) {
                  final isSelected = provider.selectedLanguage == language;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24.0),
                    title: Text(
                      language[0].toUpperCase() + language.substring(1),
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF1ED760) : Colors.white,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: Color(0xFF1ED760))
                        : null,
                    onTap: () {
                      provider.setLanguage(language);
                      Navigator.pop(context);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final isWide = ResponsiveHelper.isWide(context);
    final hPadding = ResponsiveHelper.contentHorizontalPadding(context);

    return Consumer<TrendingProvider>(
      builder: (context, provider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Trending Now',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showLanguageSelectionSheet(context, provider),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF222222),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        children: [
                          Text(
                            provider.selectedLanguage.isNotEmpty
                                ? provider.selectedLanguage[0].toUpperCase() +
                                    provider.selectedLanguage.substring(1)
                                : 'Hindi',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down, color: Colors.white70, size: 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (provider.isLoading)
              const Padding(
                padding: EdgeInsets.all(32.0),
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFF1ED760)),
                ),
              )
            else if (provider.errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(
                  child: Text(
                    provider.errorMessage,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              )
            else if (isWide)
              // Responsive Grid on Tablet / Desktop
              Padding(
                padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 8.0),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 3 : 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 80,
                  ),
                  itemCount: provider.trendingSongs.length,
                  itemBuilder: (context, index) {
                    final song = provider.trendingSongs[index];
                    return _TrendingSongCard(
                      song: song,
                      onTap: () {
                        Provider.of<AudioProvider>(context, listen: false).playQueue(
                          provider.trendingSongs.whereType<SongModel>().toList(),
                          initialIndex: index,
                        );
                        if (!ResponsiveHelper.isWide(context)) {
                          context.push('/playing');
                        }
                      },
                    );
                  },
                ),
              )
            else
              // Mobile Single Column List
              ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 8.0),
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: provider.trendingSongs.length,
                itemBuilder: (context, index) {
                  final song = provider.trendingSongs[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: _TrendingSongCard(
                      song: song,
                      onTap: () {
                        Provider.of<AudioProvider>(context, listen: false).playQueue(
                          provider.trendingSongs.whereType<SongModel>().toList(),
                          initialIndex: index,
                        );
                        context.push('/playing');
                      },
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _TrendingSongCard extends StatefulWidget {
  final SongModel song;
  final VoidCallback onTap;

  const _TrendingSongCard({
    required this.song,
    required this.onTap,
  });

  @override
  State<_TrendingSongCard> createState() => _TrendingSongCardState();
}

class _TrendingSongCardState extends State<_TrendingSongCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final wishlistProvider = Provider.of<WishlistProvider>(context);
    final isLiked = wishlistProvider.isWishlisted(widget.song.id);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(10.0),
          decoration: BoxDecoration(
            color: _isHovered ? const Color(0xFF2C2C36) : const Color(0xFF1E1E24),
            borderRadius: BorderRadius.circular(14.0),
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFF1ED760).withValues(alpha: 0.3)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.0),
                    child: CustomNetworkImage(
                      widget.song.bestImageUrl.isNotEmpty
                          ? widget.song.bestImageUrl
                          : 'https://via.placeholder.com/60',
                      width: 58,
                      height: 58,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (_isHovered)
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Color(0xFF1ED760),
                        size: 28,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.song.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: _isHovered ? const Color(0xFF1ED760) : Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      widget.song.primaryArtists,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: isLiked ? const Color(0xFF1ED760) : Colors.white54,
                  size: 20,
                ),
                onPressed: () {
                  wishlistProvider.toggleWishlist(widget.song);
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white54, size: 20),
                color: const Color(0xFF22222A),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onSelected: (val) {
                  if (val == 'playlist') {
                    showAddToPlaylistSheet(context, widget.song);
                  } else if (val == 'queue') {
                    Provider.of<AudioProvider>(context, listen: false).addToQueue(widget.song);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added "${widget.song.name}" to queue'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'playlist',
                    child: Row(
                      children: [
                        Icon(Icons.playlist_add, color: Colors.white, size: 18),
                        SizedBox(width: 10),
                        Text('Add to playlist', style: TextStyle(color: Colors.white, fontSize: 13)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'queue',
                    child: Row(
                      children: [
                        Icon(Icons.queue_music, color: Colors.white, size: 18),
                        SizedBox(width: 10),
                        Text('Add to queue', style: TextStyle(color: Colors.white, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
