import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/audio_provider.dart';
import '../../../../core/providers/wishlist_provider.dart';
import '../../../../core/presentation/widgets/main_header.dart';
import '../../../../core/presentation/widgets/custom_network_image.dart';
import '../../../../core/presentation/widgets/add_to_playlist_sheet.dart';
import '../../../../core/presentation/utils/responsive_helper.dart';
import '../widgets/playlist_section.dart';
import '../widgets/recent_searches_section.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/trending_right_now_section.dart';
import '../providers/search_provider.dart';
import '../../data/models/song_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onRecentSearchTapped(String query) {
    _searchController.text = query;
    Provider.of<SearchProvider>(context, listen: false).searchSongs(query);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = ResponsiveHelper.isWide(context);
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final hPadding = ResponsiveHelper.contentHorizontalPadding(context);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(hPadding, 16, hPadding, 8),
              child: const Text(
                'Search',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            SearchBarWidget(controller: _searchController),
            const SizedBox(height: 8),
            Expanded(
              child: Consumer<SearchProvider>(
                builder: (context, searchProvider, child) {
                  if (searchProvider.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: Color(0xFF1ED760)),
                    );
                  }

                  if (searchProvider.errorMessage.isNotEmpty) {
                    return Center(
                      child: Text(
                        searchProvider.errorMessage,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    );
                  }

                  if (searchProvider.searchResults.isNotEmpty) {
                    final results = searchProvider.searchResults;

                    if (isWide) {
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: hPadding),
                        child: GridView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 32),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isDesktop ? 3 : 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            mainAxisExtent: 78,
                          ),
                          itemCount: results.length,
                          itemBuilder: (context, index) {
                            final song = results[index];
                            return _SearchSongTile(
                              song: song,
                              onTap: () {
                                Provider.of<AudioProvider>(context, listen: false)
                                    .playQueue(results, initialIndex: index);
                              },
                            );
                          },
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: EdgeInsets.fromLTRB(hPadding, 0, hPadding, 100),
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final song = results[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: _SearchSongTile(
                            song: song,
                            onTap: () {
                              Provider.of<AudioProvider>(context, listen: false)
                                  .playQueue(results, initialIndex: index);
                              context.push('/playing');
                            },
                          ),
                        );
                      },
                    );
                  }

                  // Default view when not searching
                  return SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: isWide ? 32.0 : 100.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (searchProvider.recentSearches.isNotEmpty)
                            RecentSearchesSection(
                              recentSearches: searchProvider.recentSearches,
                              onSearchTapped: _onRecentSearchTapped,
                              onClearTapped: () {
                                searchProvider.clearRecentSearches();
                              },
                            ),
                          const TrendingRightNowSection(),
                          const PlaylistSection(),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchSongTile extends StatefulWidget {
  final SongModel song;
  final VoidCallback onTap;

  const _SearchSongTile({
    required this.song,
    required this.onTap,
  });

  @override
  State<_SearchSongTile> createState() => _SearchSongTileState();
}

class _SearchSongTileState extends State<_SearchSongTile> {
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
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _isHovered ? const Color(0xFF282832) : const Color(0xFF1E1E24),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFF1ED760).withValues(alpha: 0.3)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomNetworkImage(
                  widget.song.bestImageUrl,
                  width: 54,
                  height: 54,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.song.name,
                      style: TextStyle(
                        color: _isHovered ? const Color(0xFF1ED760) : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.song.primaryArtists,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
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
              IconButton(
                icon: const Icon(Icons.playlist_add, color: Colors.white54, size: 22),
                tooltip: 'Add to Playlist',
                onPressed: () {
                  showAddToPlaylistSheet(context, widget.song);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
