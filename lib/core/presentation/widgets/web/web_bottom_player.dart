import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import '../../../providers/audio_provider.dart';
import '../../../providers/wishlist_provider.dart';
import '../add_to_playlist_sheet.dart';
import '../custom_network_image.dart';
import 'web_queue_sheet.dart';

class WebBottomPlayer extends StatefulWidget {
  const WebBottomPlayer({super.key});

  @override
  State<WebBottomPlayer> createState() => _WebBottomPlayerState();
}

class _WebBottomPlayerState extends State<WebBottomPlayer> {
  double _volume = 1.0;
  bool _isMuted = false;
  double _preMuteVolume = 1.0;

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final audioProvider = Provider.of<AudioProvider>(context);
    final currentSong = audioProvider.currentSong;
    final wishlistProvider = Provider.of<WishlistProvider>(context);
    final isLiked = currentSong != null && wishlistProvider.isWishlisted(currentSong.id);

    return Container(
      height: 90,
      decoration: const BoxDecoration(
        color: Color(0xFF14141A),
        border: Border(
          top: BorderSide(
            color: Color(0xFF22222C),
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // ─── Left: Song Info & Quick Actions (Fixed width ~260) ───
          SizedBox(
            width: 260,
            child: currentSong != null
                ? Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CustomNetworkImage(
                          currentSong.bestImageUrl,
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
                              currentSong.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              currentSong.primaryArtists,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 11,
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
                          color: isLiked ? const Color(0xFF1ED760) : Colors.white60,
                          size: 20,
                        ),
                        splashRadius: 18,
                        tooltip: isLiked ? 'Remove from Wishlist' : 'Add to Wishlist',
                        onPressed: () {
                          wishlistProvider.toggleWishlist(currentSong);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.playlist_add, color: Colors.white60, size: 22),
                        splashRadius: 18,
                        tooltip: 'Add to Playlist',
                        onPressed: () {
                          showAddToPlaylistSheet(context, currentSong);
                        },
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F1F26),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.music_note, color: Colors.white30, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Select a song to play',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
          ),

          // ─── Center: Main Playback Controls & Scrubber (Flexible) ───
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Top control buttons row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Shuffle button
                    StreamBuilder<bool>(
                      stream: audioProvider.player.shuffleModeEnabledStream,
                      builder: (context, snapshot) {
                        final isShuffle = snapshot.data ?? false;
                        return IconButton(
                          icon: Icon(
                            Icons.shuffle,
                            color: isShuffle ? const Color(0xFF1ED760) : Colors.white60,
                            size: 18,
                          ),
                          splashRadius: 18,
                          tooltip: 'Shuffle',
                          onPressed: currentSong == null
                              ? null
                              : () => audioProvider.player.setShuffleModeEnabled(!isShuffle),
                        );
                      },
                    ),

                    // Previous song
                    IconButton(
                      icon: const Icon(Icons.skip_previous, color: Colors.white, size: 24),
                      splashRadius: 20,
                      tooltip: 'Previous',
                      onPressed: (currentSong == null || !audioProvider.hasPrevious)
                          ? null
                          : () => audioProvider.playPrevious(),
                    ),
                    const SizedBox(width: 6),

                    // Play / Pause central button
                    StreamBuilder<PlayerState>(
                      stream: audioProvider.player.playerStateStream,
                      builder: (context, snapshot) {
                        final playerState = snapshot.data;
                        final isPlaying = playerState?.playing ?? false;
                        final isBuffering = playerState?.processingState == ProcessingState.buffering ||
                            playerState?.processingState == ProcessingState.loading;

                        return Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: Color(0xFF1ED760),
                            shape: BoxShape.circle,
                          ),
                          child: isBuffering
                              ? const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.black,
                                  ),
                                )
                              : IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: Icon(
                                    isPlaying ? Icons.pause : Icons.play_arrow,
                                    color: Colors.black,
                                    size: 24,
                                  ),
                                  onPressed: currentSong == null
                                      ? null
                                      : () {
                                          if (isPlaying) {
                                            audioProvider.pause();
                                          } else {
                                            audioProvider.resume();
                                          }
                                        },
                                ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),

                    // Next song
                    IconButton(
                      icon: const Icon(Icons.skip_next, color: Colors.white, size: 24),
                      splashRadius: 20,
                      tooltip: 'Next',
                      onPressed: (currentSong == null || !audioProvider.hasNext)
                          ? null
                          : () => audioProvider.playNext(),
                    ),

                    // Loop mode button
                    StreamBuilder<LoopMode>(
                      stream: audioProvider.player.loopModeStream,
                      builder: (context, snapshot) {
                        final loopMode = snapshot.data ?? LoopMode.off;
                        final isLoopAll = loopMode == LoopMode.all;
                        final isLoopOne = loopMode == LoopMode.one;

                        return IconButton(
                          icon: Icon(
                            isLoopOne ? Icons.repeat_one : Icons.repeat,
                            color: (isLoopAll || isLoopOne)
                                ? const Color(0xFF1ED760)
                                : Colors.white60,
                            size: 18,
                          ),
                          splashRadius: 18,
                          tooltip: isLoopOne ? 'Repeat: One' : (isLoopAll ? 'Repeat: All' : 'Repeat: Off'),
                          onPressed: currentSong == null
                              ? null
                              : () {
                                  if (loopMode == LoopMode.off) {
                                    audioProvider.setLoopMode(LoopMode.all);
                                  } else if (loopMode == LoopMode.all) {
                                    audioProvider.setLoopMode(LoopMode.one);
                                  } else {
                                    audioProvider.setLoopMode(LoopMode.off);
                                  }
                                },
                        );
                      },
                    ),
                  ],
                ),

                // Scrubber row
                StreamBuilder<Duration>(
                  stream: audioProvider.player.positionStream,
                  builder: (context, posSnap) {
                    final position = posSnap.data ?? Duration.zero;
                    return StreamBuilder<Duration?>(
                      stream: audioProvider.player.durationStream,
                      builder: (context, durSnap) {
                        final duration = durSnap.data ?? Duration.zero;
                        final maxVal = duration.inMilliseconds.toDouble();
                        final curVal = position.inMilliseconds.toDouble().clamp(0.0, maxVal > 0 ? maxVal : 0.0);

                        return Row(
                          children: [
                            Text(
                              _formatDuration(position),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 3,
                                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                                  activeTrackColor: const Color(0xFF1ED760),
                                  inactiveTrackColor: const Color(0xFF33333E),
                                  thumbColor: Colors.white,
                                  overlayColor: const Color(0xFF1ED760).withValues(alpha: 0.2),
                                ),
                                child: Slider(
                                  value: curVal,
                                  min: 0.0,
                                  max: maxVal > 0 ? maxVal : 1.0,
                                  onChanged: (val) {
                                    if (currentSong != null) {
                                      audioProvider.player.seek(Duration(milliseconds: val.toInt()));
                                    }
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formatDuration(duration),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),

          // ─── Right: Volume & Queue & Full Screen Controls (Fixed width ~260) ───
          SizedBox(
            width: 260,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Queue Button
                IconButton(
                  icon: const Icon(Icons.queue_music, color: Colors.white70, size: 20),
                  splashRadius: 18,
                  tooltip: 'Play Queue',
                  onPressed: () => showWebQueueDialog(context),
                ),

                // Volume Mute / Unmute Toggle
                IconButton(
                  icon: Icon(
                    _isMuted || _volume == 0
                        ? Icons.volume_off
                        : (_volume < 0.5 ? Icons.volume_down : Icons.volume_up),
                    color: Colors.white70,
                    size: 20,
                  ),
                  splashRadius: 18,
                  tooltip: _isMuted ? 'Unmute' : 'Mute',
                  onPressed: () {
                    setState(() {
                      if (_isMuted) {
                        _volume = _preMuteVolume;
                        _isMuted = false;
                        audioProvider.player.setVolume(_volume);
                      } else {
                        _preMuteVolume = _volume;
                        _volume = 0;
                        _isMuted = true;
                        audioProvider.player.setVolume(0);
                      }
                    });
                  },
                ),

                // Volume Slider
                SizedBox(
                  width: 90,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                      activeTrackColor: Colors.white,
                      inactiveTrackColor: const Color(0xFF33333E),
                      thumbColor: Colors.white,
                    ),
                    child: Slider(
                      value: _volume,
                      min: 0.0,
                      max: 1.0,
                      onChanged: (val) {
                        setState(() {
                          _volume = val;
                          _isMuted = val == 0;
                          audioProvider.player.setVolume(val);
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(width: 4),

                // Fullscreen / Dedicated Player Screen Button
                IconButton(
                  icon: const Icon(Icons.open_in_full, color: Colors.white70, size: 18),
                  splashRadius: 18,
                  tooltip: 'Full Screen Player',
                  onPressed: () {
                    context.push('/playing');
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

