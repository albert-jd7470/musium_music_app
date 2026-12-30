import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:musium_music_app/core/presentation/widgets/custom_network_image.dart';
import '../../../../core/models/featured_item_model.dart';
import '../../../../core/presentation/utils/responsive_helper.dart';
import '../providers/trending_provider.dart';
import '../../../../core/services/playlist_service.dart';
import '../screens/feature_playlist_screen.dart';

class FeaturedSection extends StatefulWidget {
  const FeaturedSection({super.key});

  @override
  State<FeaturedSection> createState() => _FeaturedSectionState();
}

class _FeaturedSectionState extends State<FeaturedSection> {
  List<FeaturedItemModel>? _featuredItems;
  bool _isLoading = true;
  String? _lastLanguage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newLanguage = Provider.of<TrendingProvider>(context).selectedLanguage;
    if (_lastLanguage != newLanguage) {
      _lastLanguage = newLanguage;
      _loadFeaturedItems(newLanguage);
    }
  }

  Future<void> _loadFeaturedItems(String language) async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final items = await PlaylistService.fetchFeaturedPlaylists(language);
      
      if (mounted) {
        setState(() {
          _featuredItems = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading featured items: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hPadding = ResponsiveHelper.contentHorizontalPadding(context);

    if (_isLoading) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 8.0),
            child: const Text(
              'Featured',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(
            height: 300,
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFF1ED760)),
            ),
          ),
        ],
      );
    }

    if (_featuredItems == null || _featuredItems!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 8.0),
          child: const Text(
            'Featured Playlists',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(
          height: 300,
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: hPadding),
            scrollDirection: Axis.horizontal,
            itemCount: _featuredItems!.length,
            itemBuilder: (context, index) {
              final item = _featuredItems![index];
              return _FeaturedCard(item: item);
            },
          ),
        ),
      ],
    );
  }
}

class _FeaturedCard extends StatefulWidget {
  final FeaturedItemModel item;
  const _FeaturedCard({required this.item});

  @override
  State<_FeaturedCard> createState() => _FeaturedCardState();
}

class _FeaturedCardState extends State<_FeaturedCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) => FeaturePlaylistScreen(featuredItem: widget.item),
            ),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 230,
          margin: const EdgeInsets.only(right: 16.0, top: 4, bottom: 4),
          decoration: BoxDecoration(
            color: _isHovered ? const Color(0xFF2C2C36) : const Color(0xFF1E1E24),
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    )
                  ]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20.0),
                    topRight: Radius.circular(20.0),
                  ),
                  child: widget.item.imageUrl.isNotEmpty
                      ? CustomNetworkImage(
                          widget.item.imageUrl,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: double.infinity,
                          color: Colors.grey[850],
                          child: const Icon(Icons.music_note, color: Colors.white, size: 50),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.subtitle,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.55),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.item.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isHovered ? const Color(0xFF1ED760) : const Color(0xFFE0E0E0),
                      ),
                      padding: const EdgeInsets.all(10.0),
                      child: Icon(
                        Icons.play_arrow,
                        color: _isHovered ? Colors.black : Colors.black,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
