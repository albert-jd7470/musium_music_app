import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import '../providers/audio_provider.dart';
import '../router/app_router.dart';

class AppUpdateService {
  AppUpdateService._();

  static const MethodChannel _restartChannel =
      MethodChannel('com.company.musium/app_restart');
  static const UpdateTrack _track = UpdateTrack.stable;
  static const Duration _checkTimeout = Duration(seconds: 15);
  static const Duration _resumeCheckCooldown = Duration(minutes: 30);
  static const Duration _dismissCooldown = Duration(hours: 6);

  static final ShorebirdUpdater _updater = ShorebirdUpdater();
  static bool _isChecking = false;
  static bool _isDialogShowing = false;
  static DateTime? _lastCheckedAt;
  static DateTime? _dismissedAt;

  static bool get isSupported => !kIsWeb && _updater.isAvailable;

  static Future<int?> readCurrentPatchNumber() async {
    if (!isSupported) return null;
    try {
      final patch = await _updater.readCurrentPatch();
      return patch?.number;
    } catch (e) {
      debugPrint('Error reading current Shorebird patch: $e');
      return null;
    }
  }

  static Future<int?> readNextPatchNumber() async {
    if (!isSupported) return null;
    try {
      final patch = await _updater.readNextPatch();
      return patch?.number;
    } catch (e) {
      debugPrint('Error reading next Shorebird patch: $e');
      return null;
    }
  }

  /// Checks for a Shorebird update and shows a themed popup dialog when an
  /// update is available or ready to apply.
  ///
  /// When [isAutoCheck] is true (app launch / resume), checks are throttled
  /// and honor the user's "Later" dismissal cooldown so the app never nags.
  /// Manual checks (from Profile -> Check for Updates) always run immediately.
  static Future<void> checkAndPrompt(
    BuildContext context, {
    bool silentIfUpToDate = true,
    bool isAutoCheck = false,
  }) async {
    if (_isChecking || _isDialogShowing) return;

    if (kIsWeb) {
      if (!silentIfUpToDate && context.mounted) {
        _showSnackBar(context, 'Web automatically runs the latest version.');
      }
      return;
    }

    if (!_updater.isAvailable) {
      if (!silentIfUpToDate && context.mounted) {
        _showSnackBar(
          context,
          'Update checks are only available in Shorebird release builds.',
        );
      }
      return;
    }

    final now = DateTime.now();
    if (isAutoCheck) {
      if (_dismissedAt != null &&
          now.difference(_dismissedAt!) < _dismissCooldown) {
        return;
      }
      if (_lastCheckedAt != null &&
          now.difference(_lastCheckedAt!) < _resumeCheckCooldown) {
        return;
      }
    }

    _isChecking = true;
    _lastCheckedAt = now;

    UpdateStatus status;
    try {
      status = await _updater
          .checkForUpdate(track: _track)
          .timeout(_checkTimeout);
    } catch (e) {
      debugPrint('Error checking for Shorebird update: $e');
      if (!silentIfUpToDate) {
        final targetContext = rootNavigatorKey.currentContext ?? context;
        if (targetContext.mounted) {
          _showSnackBar(targetContext, 'Could not check for updates right now.');
        }
      }
      return;
    } finally {
      _isChecking = false;
    }

    final dialogContext = rootNavigatorKey.currentContext ?? context;
    if (!dialogContext.mounted) return;

    switch (status) {
      case UpdateStatus.outdated:
        await _showUpdateDialog(
          dialogContext,
          initialPhase: _UpdatePhase.available,
        );
        break;
      case UpdateStatus.restartRequired:
        final nextPatch = await readNextPatchNumber();
        final currentContext = rootNavigatorKey.currentContext ?? dialogContext;
        if (!currentContext.mounted) return;
        await _showUpdateDialog(
          currentContext,
          initialPhase: _UpdatePhase.restartRequired,
          downloadedPatchNumber: nextPatch,
        );
        break;
      case UpdateStatus.upToDate:
        if (!silentIfUpToDate) {
          final patchNumber = await readCurrentPatchNumber();
          final currentContext = rootNavigatorKey.currentContext ?? dialogContext;
          if (currentContext.mounted) {
            final label = patchNumber != null
                ? 'You are on the latest version (Patch #$patchNumber).'
                : 'You are on the latest version.';
            _showSnackBar(currentContext, label);
          }
        }
        break;
      case UpdateStatus.unavailable:
        if (!silentIfUpToDate) {
          _showSnackBar(dialogContext, 'Updates are currently unavailable.');
        }
        break;
    }
  }

  static Future<void> _showUpdateDialog(
    BuildContext context, {
    required _UpdatePhase initialPhase,
    int? downloadedPatchNumber,
  }) async {
    if (_isDialogShowing) return;
    _isDialogShowing = true;

    try {
      final dismissedByLater = await showDialog<bool>(
        context: context,
        useRootNavigator: true,
        barrierDismissible: false,
        builder: (_) => _UpdateDialog(
          updater: _updater,
          track: _track,
          initialPhase: initialPhase,
          initialPatchNumber: downloadedPatchNumber,
          onRestartRequested: () => _restartApp(context),
        ),
      );
      if (dismissedByLater == true) {
        _dismissedAt = DateTime.now();
      }
    } finally {
      _isDialogShowing = false;
    }
  }

  static Future<void> _restartApp(BuildContext context) async {
    // Gracefully stop active audio playback so the foreground notification
    // is released before a cold restart.
    try {
      final navContext = rootNavigatorKey.currentContext ?? context;
      if (navContext.mounted) {
        final audioProvider = Provider.of<AudioProvider>(
          navContext,
          listen: false,
        );
        await audioProvider.stopAndClear().timeout(
              const Duration(seconds: 2),
              onTimeout: () {},
            );
      }
    } catch (e) {
      debugPrint('Error stopping audio before restart: $e');
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final restarted =
            await _restartChannel.invokeMethod<bool>('restartApp');
        if (restarted == true) return;
      } catch (e) {
        debugPrint('Native Android restart failed, falling back to pop: $e');
      }
      await SystemNavigator.pop();
    }
  }

  static void _showSnackBar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF282834),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

enum _UpdatePhase {
  available,
  downloading,
  restartRequired,
  error,
}

class _UpdateDialog extends StatefulWidget {
  final ShorebirdUpdater updater;
  final UpdateTrack track;
  final _UpdatePhase initialPhase;
  final int? initialPatchNumber;
  final Future<void> Function() onRestartRequested;

  const _UpdateDialog({
    required this.updater,
    required this.track,
    required this.initialPhase,
    required this.onRestartRequested,
    this.initialPatchNumber,
  });

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  static const Color _accentColor = Color(0xFF1ED760);
  static const Color _cardColor = Color(0xFF1E1E24);

  late _UpdatePhase _phase;
  int? _patchNumber;
  String? _errorMessage;
  bool _isRestarting = false;

  @override
  void initState() {
    super.initState();
    _phase = widget.initialPhase;
    _patchNumber = widget.initialPatchNumber;
  }

  Future<void> _startDownload() async {
    setState(() {
      _phase = _UpdatePhase.downloading;
      _errorMessage = null;
    });

    try {
      await widget.updater.update(track: widget.track);
      int? nextPatch;
      try {
        final patch = await widget.updater.readNextPatch();
        nextPatch = patch?.number;
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        _patchNumber = nextPatch;
        _phase = _UpdatePhase.restartRequired;
      });
    } on UpdateException catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.error;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.error;
        _errorMessage =
            'Failed to download the update. Please check your connection and try again.';
      });
    }
  }

  Future<void> _handleRestartTap() async {
    if (_isRestarting) return;
    setState(() => _isRestarting = true);
    await widget.onRestartRequested();
    if (mounted) {
      setState(() => _isRestarting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    return PopScope(
      canPop: _phase != _UpdatePhase.downloading && !_isRestarting,
      child: AlertDialog(
        backgroundColor: _cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildIcon(),
              const SizedBox(height: 16),
              Text(
                _title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _message(isAndroid: isAndroid),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              if (_phase == _UpdatePhase.downloading) ...[
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    color: _accentColor,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: _buildActions(context, isAndroid: isAndroid),
      ),
    );
  }

  Widget _buildIcon() {
    switch (_phase) {
      case _UpdatePhase.available:
        return Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: _accentColor.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.system_update_rounded,
            color: _accentColor,
            size: 28,
          ),
        );
      case _UpdatePhase.downloading:
        return const SizedBox(
          width: 52,
          height: 52,
          child: Padding(
            padding: EdgeInsets.all(6),
            child: CircularProgressIndicator(
              color: _accentColor,
              strokeWidth: 3.5,
            ),
          ),
        );
      case _UpdatePhase.restartRequired:
        return Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: _accentColor.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: _accentColor,
            size: 30,
          ),
        );
      case _UpdatePhase.error:
        return Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.error_outline_rounded,
            color: Colors.redAccent,
            size: 30,
          ),
        );
    }
  }

  String get _title {
    switch (_phase) {
      case _UpdatePhase.available:
        return 'New Version Available';
      case _UpdatePhase.downloading:
        return 'Downloading Update';
      case _UpdatePhase.restartRequired:
        return 'Update Ready';
      case _UpdatePhase.error:
        return 'Download Failed';
    }
  }

  String _message({required bool isAndroid}) {
    switch (_phase) {
      case _UpdatePhase.available:
        return 'A new version of Musium is available. Download it now to get the latest fixes and improvements.';
      case _UpdatePhase.downloading:
        return 'Downloading the latest update. Please keep the app open until it finishes...';
      case _UpdatePhase.restartRequired:
        final versionText =
            _patchNumber != null ? 'Patch #$_patchNumber' : 'The update';
        if (isAndroid) {
          return '$versionText has finished downloading. Tap Restart App to apply it now.';
        }
        return '$versionText has finished downloading. Please close Musium from the app switcher and reopen it to apply the update.';
      case _UpdatePhase.error:
        return _errorMessage ??
            'Failed to download the update. Please check your connection and try again.';
    }
  }

  List<Widget> _buildActions(BuildContext context, {required bool isAndroid}) {
    switch (_phase) {
      case _UpdatePhase.available:
        return [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Later',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
            ),
          ),
          ElevatedButton.icon(
            onPressed: _startDownload,
            icon: const Icon(Icons.download_rounded, size: 18),
            label: const Text(
              'Download',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _accentColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ];
      case _UpdatePhase.downloading:
        return const [];
      case _UpdatePhase.restartRequired:
        if (isAndroid) {
          return [
            TextButton(
              onPressed: _isRestarting
                  ? null
                  : () => Navigator.of(context).pop(true),
              child: Text(
                'Later',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _isRestarting ? null : _handleRestartTap,
              icon: _isRestarting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    )
                  : const Icon(Icons.restart_alt_rounded, size: 18),
              label: Text(
                _isRestarting ? 'Restarting...' : 'Restart App',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ];
        }
        return [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _accentColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text(
              'Got It',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ];
      case _UpdatePhase.error:
        return [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Close',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.65)),
            ),
          ),
          ElevatedButton(
            onPressed: _startDownload,
            style: ElevatedButton.styleFrom(
              backgroundColor: _accentColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text(
              'Retry',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ];
    }
  }
}
