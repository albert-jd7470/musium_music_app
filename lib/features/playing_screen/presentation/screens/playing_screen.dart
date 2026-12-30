import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../features/home_screen/data/dummy_data.dart';
import '../../../../features/search_screen/data/models/song_model.dart';
import '../../../../core/providers/audio_provider.dart';
import '../../../../core/presentation/widgets/custom_network_image.dart';
import '../../../../core/presentation/utils/responsive_helper.dart';
import '../widgets/album_art_display.dart';
import '../widgets/player_controls_card.dart';
import '../widgets/playing_header.dart';
import '../widgets/up_next_indicator.dart';
import '../widgets/artist_info_section.dart';

class PlayingScreen extends StatelessWidget {
  final SongModel? song;
  const PlayingScreen({super.key, this.song});

  @override
  Widget build(BuildContext context) {
    final isWide = ResponsiveHelper.isWide(context);

    return Consumer<AudioProvider>(
      builder: (context, audioProvider, child) {
        final currentSong = audioProvider.currentSong ?? song;
        
        final String title = currentSong != null ? currentSong.name : DummyData.currentSong.title;
        final String artist = currentSong != null ? currentSong.primaryArtists : DummyData.currentSong.artist;
        final String imageUrl = (currentSong != null && currentSong.bestImageUrl.isNotEmpty) 
            ? currentSong.bestImageUrl 
            : DummyData.currentSong.imageUrl;
        final String albumName = (currentSong != null && currentSong.albumName.isNotEmpty) 
            ? currentSong.albumName 
            : DummyData.currentSong.albumName;

        return Scaffold(
          body: Stack(
            children: [
              // Background Image with Blur
              Positioned.fill(
                child: CustomNetworkImage(
                  imageUrl,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 50.0, sigmaY: 50.0),
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.55),
                  ),
                ),
              ),
              // Content
              SafeArea(
                child: isWide
                    ? Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1100),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                                      onPressed: () => context.pop(),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      albumName.isNotEmpty ? albumName : 'Now Playing',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                Expanded(
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      // Left: Album Art
                                      Expanded(
                                        flex: 5,
                                        child: Center(
                                          child: Hero(
                                            tag: 'album_art',
                                            child: Container(
                                              constraints: const BoxConstraints(maxWidth: 420, maxHeight: 420),
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(24),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black.withValues(alpha: 0.6),
                                                    blurRadius: 32,
                                                    offset: const Offset(0, 16),
                                                  ),
                                                ],
                                              ),
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(24),
                                                child: CustomNetworkImage(
                                                  imageUrl,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 48),
                                      // Right: Controls & Details
                                      Expanded(
                                        flex: 5,
                                        child: SingleChildScrollView(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              PlayerControlsCard(
                                                title: title,
                                                artist: artist,
                                                song: currentSong,
                                                player: audioProvider.player,
                                              ),
                                              const SizedBox(height: 16),
                                              ArtistInfoSection(
                                                artistsList: currentSong?.primaryArtistsList ?? [],
                                                fallbackImageUrl: imageUrl,
                                              ),
                                              const SizedBox(height: 16),
                                              const UpNextIndicator(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          PlayingHeader(albumName: albumName, currentSong: currentSong),
                          const SizedBox(height: 16),
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  AlbumArtDisplay(imageUrl: imageUrl),
                                  const SizedBox(height: 32),
                                  PlayerControlsCard(
                                    title: title,
                                    artist: artist,
                                    song: currentSong,
                                    player: audioProvider.player,
                                  ),
                                  ArtistInfoSection(
                                    artistsList: currentSong?.primaryArtistsList ?? [],
                                    fallbackImageUrl: imageUrl,
                                  ),
                                  const UpNextIndicator(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
