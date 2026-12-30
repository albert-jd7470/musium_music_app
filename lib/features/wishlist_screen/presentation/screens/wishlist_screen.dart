import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/presentation/widgets/main_header.dart';
import '../../../../core/presentation/widgets/custom_network_image.dart';
import '../../../../core/presentation/widgets/add_to_playlist_sheet.dart';
import '../../../../core/presentation/utils/responsive_helper.dart';
import '../../../../core/providers/wishlist_provider.dart';
import '../../../../core/providers/audio_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../widgets/filter_chips_section.dart';
import '../widgets/library_header.dart';
import '../../../search_screen/data/models/song_model.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = ResponsiveHelper.isWide(context);
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final hPadding = ResponsiveHelper.contentHorizontalPadding(context);

    if (isWide) {
      return Scaffold(
        backgroundColor: const Color(0xFF121212),
        body: Consumer2<WishlistProvider, AuthProvider>(
          builder: (context, wishlistProvider, authProvider, _) {
            final wishlist = wishlistProvider.wishlist;
            final user = authProvider.userModel;

            return CustomScrollView(
              slivers: [
                // ─── Hero Header for Web ───
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(hPadding, 32, hPadding, 24),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF3B1E54), Color(0xFF121212)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF450AF5), Color(0xFF8E8EE5)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF450AF5).withValues(alpha: 0.4),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.favorite,
                            color: Colors.white,
                            size: 64,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'PLAYLIST',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Liked Songs',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 42,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundImage: AssetImage(
                                      'assets/avatar/${user?.avatarId ?? 'avatar-1.png'}',
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    user != null ? '${user.firstName} ${user.lastName}'.trim() : 'You',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    ' • ${wishlist.length} songs',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.6),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (wishlist.isNotEmpty)
                          ElevatedButton.icon(
                            icon: const Icon(Icons.play_arrow, color: Colors.black, size: 28),
                            label: const Text(
                              'Play All',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1ED760),
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () {
                              Provider.of<AudioProvider>(context, listen: false)
                                  .playQueue(wishlist, initialIndex: 0);
                            },
                          ),
                      ],
                    ),
                  ),
                ),

                // ─── Content ───
                if (wishlist.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            color: Colors.white.withValues(alpha: 0.25),
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Your wishlist is empty',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Songs you like while exploring will appear here.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(hPadding, 16, hPadding, 40),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isDesktop ? 3 : 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        mainAxisExtent: 80,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final song = wishlist[index];
                          return _WishlistSongTile(
                            song: song,
                            index: index,
                            onTap: () {
                              Provider.of<AudioProvider>(context, listen: false)
                                  .playQueue(wishlist, initialIndex: index);
                            },
                            onRemove: () {
                              wishlistProvider.removeFromWishlist(song.id);
                            },
                          );
                        },
                        childCount: wishlist.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
    }

    // ─── Mobile Layout ───
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Column(
          children: [
            const MainHeader(title: 'Wishlist'),
            const LibraryHeader(),
            const SizedBox(height: 8),
            const FilterChipsSection(filters: ['All', 'Songs']),
            const SizedBox(height: 16),
            Expanded(
              child: Consumer<WishlistProvider>(
                builder: (context, wishlistProvider, child) {
                  final wishlist = wishlistProvider.wishlist;

                  if (wishlist.isEmpty) {
                    return Center(
                      child: Text(
                        'Your wishlist is empty.',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 100.0),
                    itemCount: wishlist.length,
                    itemBuilder: (context, index) {
                      final song = wishlist[index];
                      return GestureDetector(
                        onTap: () {
                          Provider.of<AudioProvider>(context, listen: false).playQueue(
                            wishlist,
                            initialIndex: index,
                          );
                          context.push('/playing');
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E24),
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12.0),
                                child: CustomNetworkImage(
                                  song.bestImageUrl.isNotEmpty
                                      ? song.bestImageUrl
                                      : 'https://via.placeholder.com/56',
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 16.0),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      song.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      song.primaryArtists,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white.withValues(alpha: 0.7),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.favorite, color: Color(0xFF1ED760)),
                                onPressed: () {
                                  wishlistProvider.removeFromWishlist(song.id);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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

class _WishlistSongTile extends StatefulWidget {
  final SongModel song;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _WishlistSongTile({
    required this.song,
    required this.index,
    required this.onTap,
    required this.onRemove,
  });

  @override
  State<_WishlistSongTile> createState() => _WishlistSongTileState();
}

class _WishlistSongTileState extends State<_WishlistSongTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _isHovered ? const Color(0xFF282834) : const Color(0xFF1C1C24),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFF1ED760).withValues(alpha: 0.3)
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Text(
                '${widget.index + 1}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CustomNetworkImage(
                  widget.song.bestImageUrl,
                  width: 52,
                  height: 52,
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
                icon: const Icon(Icons.favorite, color: Color(0xFF1ED760), size: 20),
                tooltip: 'Remove from Wishlist',
                onPressed: widget.onRemove,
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
