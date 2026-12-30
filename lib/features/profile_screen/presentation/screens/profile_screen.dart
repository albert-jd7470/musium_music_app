import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/presentation/utils/responsive_helper.dart';
import '../../../../core/services/app_update_service.dart';
import '../widgets/logout_button.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_stats_row.dart';
import '../widgets/settings_item.dart';
import '../../../../features/home_screen/presentation/providers/trending_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = ResponsiveHelper.isWide(context);
    final hPadding = ResponsiveHelper.contentHorizontalPadding(context);

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF121212),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(bottom: isWide ? 32.0 : 100.0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isWide ? 760 : double.infinity,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ProfileHeaderCard(),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 24.0,
                            vertical: 16.0,
                          ),
                          child: Text(
                            'Settings',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SettingsItem(
                          icon: Icons.dark_mode_outlined,
                          title: 'Dark Mode',
                          subtitle: 'System default',
                          isHighlighted: true,
                          trailing: Switch(
                            value: true,
                            onChanged: (val) {},
                            activeColor: Colors.black,
                            activeTrackColor: Colors.white,
                          ),
                        ),
                        SettingsItem(
                          icon: Icons.language,
                          title: 'Language',
                          subtitle:
                              context
                                  .watch<TrendingProvider>()
                                  .selectedLanguage[0]
                                  .toUpperCase() +
                              context
                                  .watch<TrendingProvider>()
                                  .selectedLanguage
                                  .substring(1),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Colors.white54,
                          ),
                          onTap: () {
                            final trendingProvider = context
                                .read<TrendingProvider>();
                            showModalBottomSheet(
                              context: context,
                              useRootNavigator: true,
                              backgroundColor: const Color(0xFF1E1E1E),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(24.0),
                                ),
                              ),
                              builder: (context) {
                                return SafeArea(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 24.0,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          'Select Language',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        ...trendingProvider.availableLanguages
                                            .map((String language) {
                                              final isSelected =
                                                  trendingProvider
                                                      .selectedLanguage ==
                                                  language;
                                              return ListTile(
                                                title: Text(
                                                  language[0].toUpperCase() +
                                                      language.substring(1),
                                                  style: TextStyle(
                                                    color: isSelected
                                                        ? const Color(
                                                            0xFF1ED760,
                                                          )
                                                        : Colors.white,
                                                    fontWeight: isSelected
                                                        ? FontWeight.bold
                                                        : FontWeight.normal,
                                                  ),
                                                ),
                                                trailing: isSelected
                                                    ? const Icon(
                                                        Icons.check,
                                                        color: Color(
                                                          0xFF1ED760,
                                                        ),
                                                      )
                                                    : null,
                                                onTap: () {
                                                  trendingProvider.setLanguage(
                                                    language,
                                                  );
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
                          },
                        ),
                        if (!kIsWeb)
                          const _UpdateSettingsItem(),
                        SettingsItem(
                          icon: Icons.lock_outline,
                          title: 'Privacy Policy',
                          subtitle: 'View privacy terms and data policy',
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Colors.white54,
                          ),
                          onTap: () {
                            context.push('/privacy');
                          },
                        ),
                        SettingsItem(
                          icon: Icons.help_outline,
                          title: 'Help & Support',
                          subtitle: 'Contact us and read FAQs',
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Colors.white54,
                          ),
                          onTap: () {},
                        ),
                        const SizedBox(height: 16),
                        LogoutButton(
                          onPressed: () async {
                            await authProvider.logout();
                            if (context.mounted) {
                              context.go('/login');
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _UpdateSettingsItem extends StatefulWidget {
  const _UpdateSettingsItem();

  @override
  State<_UpdateSettingsItem> createState() => _UpdateSettingsItemState();
}

class _UpdateSettingsItemState extends State<_UpdateSettingsItem> {
  int? _patchNumber;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _loadPatchNumber();
  }

  Future<void> _loadPatchNumber() async {
    final number = await AppUpdateService.readCurrentPatchNumber();
    if (mounted) {
      setState(() => _patchNumber = number);
    }
  }

  Future<void> _handleCheck() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);
    try {
      await AppUpdateService.checkAndPrompt(
        context,
        silentIfUpToDate: false,
      );
      await _loadPatchNumber();
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = _isChecking
        ? 'Checking for updates...'
        : (_patchNumber != null
            ? 'Patch #$_patchNumber installed • Tap to check'
            : 'Tap to check for new updates');

    return SettingsItem(
      icon: Icons.system_update_rounded,
      title: 'Check for Updates',
      subtitle: subtitle,
      trailing: _isChecking
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF1ED760),
              ),
            )
          : const Icon(Icons.chevron_right, color: Colors.white54),
      onTap: _isChecking ? null : _handleCheck,
    );
  }
}
