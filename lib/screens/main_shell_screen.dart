import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../config/reader_config.dart';
import '../models/orv_state.dart';
import '../services/storage_service.dart';
import '../services/update_checker_service.dart';
import '../services/url_launcher_service.dart';
import '../theme/epilogue_theme.dart';
import 'attribute_window_screen.dart';
import 'library_screen.dart';
import 'scenario_screen.dart';
import 'settings_screen.dart';

class MainShellScreen extends StatefulWidget {
  final StorageService storageService;

  const MainShellScreen({
    super.key,
    required this.storageService,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  late ReaderConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.storageService.loadConfig();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdates());
  }

  Future<void> _checkForUpdates() async {
    final res = await UpdateCheckerService.maybeCheckForUpdates();
    if (res == null || !mounted) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EpilogueTheme.surface,
        title: Text('Update Available (v${res.latestVersion})'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 240),
          child: SingleChildScrollView(
            child: Text(
              res.releaseNotes,
              style: TextStyle(fontSize: 13, color: EpilogueTheme.textSecondary),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              UpdateCheckerService.skipVersion(res.latestVersion);
              Navigator.of(ctx).pop();
            },
            child: const Text('Skip'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Later'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              final url = res.downloadUrl ?? res.releasePageUrl;
              if (url != null) {
                UrlLauncherService.openUrl(url, context: context);
              }
            },
            child: const Text('Download'),
          ),
        ],
      ),
    );
  }

  void _onConfigChanged(ReaderConfig newConfig) {
    setState(() {
      _config = newConfig;
    });
  }

  Widget _buildAvatarIcon(OrvState state, bool isSelected) {
    if (state.customAvatarPath != null && File(state.customAvatarPath!).existsSync()) {
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: EpilogueTheme.accent.withValues(alpha: 0.35),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
          image: DecorationImage(
            image: FileImage(File(state.customAvatarPath!)),
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? EpilogueTheme.accent : EpilogueTheme.surfaceElevated,
      ),
      child: Center(
        child: Icon(
          Icons.person,
          size: 16,
          color: isSelected ? Colors.white : EpilogueTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _buildRuneIcon(bool isSelected) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      child: Text(
        'ᚱ', // Raidho Rune - the Journey & Quest
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          height: 1.0,
          color: isSelected ? EpilogueTheme.accent : EpilogueTheme.textSecondary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orvState = widget.storageService.loadOrvState();

    final screens = <Widget>[
      LibraryScreen(
        storageService: widget.storageService,
        config: _config,
        onSettingsChanged: () => setState(() => _config = widget.storageService.loadConfig()),
      ),
      ScenarioScreen(storageService: widget.storageService),
      AttributeWindowScreen(storageService: widget.storageService),
      SettingsScreen(
        initialConfig: _config,
        storageService: widget.storageService,
        onConfigChanged: _onConfigChanged,
      ),
    ];

    final safeIndex = _currentIndex.clamp(0, screens.length - 1);

    final destinations = <NavigationDestination>[
      NavigationDestination(
        icon: const Icon(Icons.auto_awesome_outlined, size: 24),
        selectedIcon: Icon(Icons.auto_awesome, size: 24, color: EpilogueTheme.accent),
        label: 'Archive',
      ),
      NavigationDestination(
        icon: _buildRuneIcon(false),
        selectedIcon: _buildRuneIcon(true),
        label: 'Scenarios',
      ),
      NavigationDestination(
        icon: _buildAvatarIcon(orvState, false),
        selectedIcon: _buildAvatarIcon(orvState, true),
        label: 'Attributes',
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_suggest_outlined, size: 24),
        selectedIcon: Icon(Icons.settings_suggest, size: 24, color: EpilogueTheme.accent),
        label: 'Settings',
      ),
    ];

    EpilogueTheme.applyConfig(_config);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(_config.uiScale),
      ),
      child: Theme(
        data: EpilogueTheme.buildThemeData(_config),
        child: Scaffold(
          backgroundColor: EpilogueTheme.background,
          body: IndexedStack(
            index: safeIndex,
            children: screens,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: EpilogueTheme.softFloatingShadow,
            ),
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: NavigationBar(
                  selectedIndex: safeIndex,
                  onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
                  backgroundColor: EpilogueTheme.surface.withValues(alpha: 0.86),
                  elevation: 0,
                  surfaceTintColor: Colors.transparent,
                  indicatorColor: EpilogueTheme.accent.withValues(alpha: 0.14),
                  indicatorShape: const StadiumBorder(),
                  destinations: destinations,
                ),
              ),
            ),
          ),
        ),
      ),
    );
}
}
