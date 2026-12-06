import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../config/reader_config.dart';
import '../models/orv_state.dart';
import '../services/epub_parser_service.dart';
import '../services/storage_service.dart';
import '../services/update_checker_service.dart';
import '../services/url_launcher_service.dart';
import '../theme/epilogue_theme.dart';
import 'attribute_window_screen.dart';
import 'library_screen.dart';
import 'modern_reader_screen.dart';
import 'archives_screen.dart';
import 'onboarding_screen.dart';
import 'scenario_screen.dart';
import 'telemetry_screen.dart';
import '../services/orv_service.dart';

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
  String _librarySearchQuery = '';
  String _archiveSearchQuery = '';
  late ReaderConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.storageService.loadConfig();
    OrvService(widget.storageService).runV008CoinRefundMigration();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdates());
  }

  Future<void> _checkForUpdates() async {
    final res = await UpdateCheckerService.maybeCheckForUpdates();
    if (res == null || !mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        bool isDownloading = false;
        double? progress;
        String? errorText;

        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final canInAppInstall = Platform.isAndroid &&
                res.downloadUrl != null &&
                res.downloadUrl!.toLowerCase().endsWith('.apk');

            return AlertDialog(
              backgroundColor: EpilogueTheme.surface,
              title: Text('Update Available (v${res.latestVersion})'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: SingleChildScrollView(
                      child: Text(
                        res.releaseNotes,
                        style: TextStyle(fontSize: 13, color: EpilogueTheme.textSecondary),
                      ),
                    ),
                  ),
                  if (isDownloading) ...[
                    const SizedBox(height: 16),
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 6),
                    Text(
                      progress != null
                          ? 'Downloading... ${(progress! * 100).toStringAsFixed(0)}%'
                          : 'Downloading...',
                      style: TextStyle(fontSize: 12, color: EpilogueTheme.textSecondary),
                    ),
                  ],
                  if (errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      errorText!,
                      style: const TextStyle(fontSize: 12, color: Colors.redAccent),
                    ),
                  ],
                ],
              ),
              actions: [
                if (!isDownloading)
                  TextButton(
                    onPressed: () {
                      UpdateCheckerService.skipVersion(res.latestVersion);
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Skip'),
                  ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(isDownloading ? 'Hide' : 'Later'),
                ),
                if (!isDownloading)
                  FilledButton(
                    onPressed: () async {
                      if (canInAppInstall) {
                        setDialogState(() {
                          isDownloading = true;
                          progress = null;
                          errorText = null;
                        });
                        try {
                          await UpdateCheckerService.downloadAndInstallAndroidApk(
                            res.downloadUrl!,
                            (p) {
                              if (ctx.mounted) {
                                setDialogState(() => progress = p);
                              }
                            },
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        } catch (e) {
                          if (ctx.mounted) {
                            setDialogState(() {
                              isDownloading = false;
                              errorText = 'Download failed: $e';
                            });
                          }
                        }
                      } else {
                        Navigator.of(ctx).pop();
                        final url = res.downloadUrl ?? res.releasePageUrl;
                        if (url != null) {
                          UrlLauncherService.openUrl(url, context: context);
                        }
                      }
                    },
                    child: Text(canInAppInstall ? 'Download & Install' : 'Download'),
                  ),
              ],
            );
          },
        );
      },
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

  void _openStatusWindow() {
    final screen = AttributeWindowScreen(
      storageService: widget.storageService,
      onConfigChanged: _onConfigChanged,
    );

    if (_config.statusWindowAsSheet) {
      showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Status Window',
        barrierColor: Colors.black.withValues(alpha: 0.45),
        transitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (ctx, anim, secAnim) {
          return Align(
            alignment: Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.9,
              child: Material(
                color: Colors.transparent,
                child: ClipRRect(
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(24)),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: EpilogueTheme.background.withValues(alpha: 0.9),
                        border: Border(left: BorderSide(color: EpilogueTheme.border)),
                      ),
                      child: screen,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        transitionBuilder: (ctx, anim, secAnim, child) {
          final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(curved),
            child: FadeTransition(opacity: curved, child: child),
          );
        },
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => screen),
      );
    }
  }

  Future<void> _openContinueReading() async {
    final books = widget.storageService.loadBooks();
    if (books.isEmpty) return;
    books.sort((a, b) => (b.lastReadTimestamp ?? 0).compareTo(a.lastReadTimestamp ?? 0));
    final recent = books.firstWhere((b) => b.lastReadTimestamp != null, orElse: () => books.first);
    final chapters = await EpubParserService.loadInitialChapterWindow(
      recent.filePath,
      initialChapterIndex: recent.lastReadChapterIndex,
    );
    if (!mounted || chapters.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ModernReaderScreen(
          book: recent,
          chapters: chapters,
          initialChapterIndex: recent.lastReadChapterIndex,
          config: widget.storageService.loadConfig(),
          storageService: widget.storageService,
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    EpilogueTheme.applyConfig(_config);
    final orvState = widget.storageService.loadOrvState();
    if (!orvState.hasCompletedOnboarding) {
      return OnboardingScreen(
        storageService: widget.storageService,
        onCompleted: () => setState(() {}),
      );
    }
    final books = widget.storageService.loadBooks();
    final hasRecentBook = books.any((b) => b.lastReadTimestamp != null) || books.isNotEmpty;

    final screens = <Widget>[
      LibraryScreen(
        storageService: widget.storageService,
        config: _config,
        searchQuery: _librarySearchQuery,
        onSettingsChanged: () => setState(() => _config = widget.storageService.loadConfig()),
      ),
      ScenarioScreen(storageService: widget.storageService),
      ArchivesScreen(
        storageService: widget.storageService,
        searchQuery: _archiveSearchQuery,
        onClearSearch: () => setState(() => _archiveSearchQuery = ''),
      ),
      TelemetryScreen(storageService: widget.storageService),
    ];

    final safeIndex = _currentIndex.clamp(0, screens.length - 1);

    EpilogueTheme.applyConfig(_config);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(_config.uiScale),
      ),
      child: Theme(
        data: EpilogueTheme.buildThemeData(_config),
        child: Scaffold(
          backgroundColor: EpilogueTheme.background,
          body: Stack(
            children: [
              IndexedStack(
                index: safeIndex,
                children: screens,
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                right: 16,
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Material(
                      color: EpilogueTheme.surface.withValues(alpha: 0.78),
                      shape: CircleBorder(
                        side: BorderSide(color: EpilogueTheme.border.withValues(alpha: 0.7)),
                      ),
                      child: InkWell(
                        onTap: _openStatusWindow,
                        customBorder: const CircleBorder(),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: _buildAvatarIcon(orvState, true),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 14,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(EpilogueTheme.radiusPill),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Container(
                          height: 54,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: EpilogueTheme.surface.withValues(alpha: 0.84),
                            borderRadius: BorderRadius.circular(EpilogueTheme.radiusPill),
                            border: Border.all(color: EpilogueTheme.border.withValues(alpha: 0.7)),
                            boxShadow: EpilogueTheme.softFloatingShadow,
                          ),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                              _buildNavItem(
                                index: 0,
                                currentIndex: safeIndex,
                                icon: Icons.auto_awesome_outlined,
                                selectedIcon: Icons.auto_awesome,
                                label: 'Archive',
                                onLongPress: _openLibrarySearchDialog,
                              ),
                              const SizedBox(width: 4),
                              _buildRuneNavItem(
                                index: 1,
                                currentIndex: safeIndex,
                                label: 'Scenarios',
                              ),
                              const SizedBox(width: 4),
                              _buildNavItem(
                                index: 2,
                                currentIndex: safeIndex,
                                icon: Icons.collections_bookmark_outlined,
                                selectedIcon: Icons.collections_bookmark,
                                label: 'Notes',
                                onLongPress: _openArchiveSearchDialog,
                              ),
                              const SizedBox(width: 4),
                              _buildNavItem(
                                index: 3,
                                currentIndex: safeIndex,
                                icon: Icons.bar_chart_outlined,
                                selectedIcon: Icons.bar_chart,
                                label: 'History',
                              ),
                            ],
                          ),
                          ),
                        ),
                      ),
                    ),
                    if (hasRecentBook) ...[
                      const SizedBox(width: 10),
                      ClipOval(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                          child: Material(
                            color: EpilogueTheme.accent.withValues(alpha: 0.92),
                            shape: const CircleBorder(),
                            elevation: 0,
                            child: InkWell(
                              onTap: _openContinueReading,
                              customBorder: const CircleBorder(),
                              child: const SizedBox(
                                width: 42,
                                height: 42,
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openLibrarySearchDialog() async {
    final ctrl = TextEditingController(text: _librarySearchQuery);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EpilogueTheme.surface,
        title: Text('Search Library', style: TextStyle(color: EpilogueTheme.textPrimary)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: TextStyle(color: EpilogueTheme.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search by title or author...',
            hintStyle: TextStyle(color: EpilogueTheme.textMuted),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, ''),
            child: Text('Clear', style: TextStyle(color: EpilogueTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Search'),
          ),
        ],
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _librarySearchQuery = result.trim();
        _currentIndex = 0;
      });
    }
  }

  Future<void> _openArchiveSearchDialog() async {
    final ctrl = TextEditingController(text: _archiveSearchQuery);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EpilogueTheme.surface,
        title: Text('Search Archives & Notes', style: TextStyle(color: EpilogueTheme.textPrimary)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: TextStyle(color: EpilogueTheme.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search highlights or bookmarks...',
            hintStyle: TextStyle(color: EpilogueTheme.textMuted),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, ''),
            child: Text('Clear', style: TextStyle(color: EpilogueTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Search'),
          ),
        ],
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _archiveSearchQuery = result.trim();
        _currentIndex = 2;
      });
    }
  }

  Widget _buildNavItem({
    required int index,
    required int currentIndex,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    VoidCallback? onLongPress,
  }) {
    final isSelected = index == currentIndex;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? EpilogueTheme.accent.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(EpilogueTheme.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? selectedIcon : icon,
              size: 20,
              color: isSelected ? EpilogueTheme.accent : EpilogueTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? EpilogueTheme.accent : EpilogueTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRuneNavItem({
    required int index,
    required int currentIndex,
    required String label,
  }) {
    final isSelected = index == currentIndex;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? EpilogueTheme.accent.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(EpilogueTheme.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRuneIcon(isSelected),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? EpilogueTheme.accent : EpilogueTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
