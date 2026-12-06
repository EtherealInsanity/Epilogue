import 'package:flutter/material.dart';
import '../theme/epilogue_theme.dart';

class ChangelogItem {
  final String version;
  final String date;
  final String title;
  final bool isLatest;
  final List<String> features;
  final List<String> fixes;

  const ChangelogItem({
    required this.version,
    required this.date,
    required this.title,
    this.isLatest = false,
    required this.features,
    required this.fixes,
  });
}

class ChangelogScreen extends StatelessWidget {
  const ChangelogScreen({super.key});

  static const List<ChangelogItem> changelogs = [
    ChangelogItem(
      version: '0.0.7',
      date: 'December 2026',
      title: "The Plagiarist's Page - 0.0.7",
      isLatest: true,
      features: [
        '3-Tab Attribute Window: Status (Profile + Star Stream Attribute Window), Shop (buy all canon items), and Edit (equip/toggle Sponsor or Modifier, Attributes, Skills, Stigmas, Fables, and Great Fables).',
        'Dedicated History Tab: Moved reading telemetry into its own History navbar tab with a 7-day reading bar chart and per-book reading time & progress.',
        'ORV Canon Expansion & Sponsors: Added canon Modifiers, Attributes, Exclusive Attributes, Skills, Exclusive Skills, Stigmas, Sponsors, Fables, and Great Fables; Modifiers are equippable only when Independent (no Sponsor).',
        '80% Price Reduction, 3x Scenario Coins & Coin Refund: Reduced all shop prices by 80%, tripled scenario coin rewards, and refunded past purchases into coins.',
        'Cleaner Navigation & Archives: Separated Notes into the bottom navbar, replaced Continue with a small circle button, made the top-right button avatar-only, and added long-press search on Archive & Notes.',
        'First-Time Onboarding: Added 4-step setup for permissions, new/existing user backup migration, starting kit selection, and app tour.',
      ],
      fixes: [
        'Removed inline search bar and book status tags from Archive & Library, and made book cover progress borders clearly visible.',
        'Synced Onboarding, Archives, History, and Attribute Window with EpilogueTheme, and ensured progression reset clears completed scenarios.',
      ],
    ),
    ChangelogItem(
      version: '0.0.6',
      date: 'December 2026',
      title: "The Plagiarist's Page - 6",
      isLatest: false,
      features: [
        'Automatic Update Notifier: Checks for new releases on startup with a 24-hour cooldown and version-skip support.',
        'In-App Android APK Updater: Download and install new Android releases directly from the update dialog.',
      ],
      fixes: [
        'Synced UpdateCheckerService version metadata with pubspec.yaml.',
      ],
    ),
    ChangelogItem(
      version: '0.0.5',
      date: 'December 2026',
      title: "The Plagiarist's Page - 5",
      features: [
        'Google Drive Cloud Sync: Full EPUB library backup and two-way cloud synchronization.',
        'Selective Data Restoration: Choose specific data categories when importing backups or pulling from cloud sync.',
        'Multi-Architecture Releases: Automated builds for arm64-v8a, armeabi-v7a, x86_64, universal APKs, and Arch Linux (.pkg.tar.zst).',
        'Privacy Policy: Added dedicated privacy policy documentation for Google OAuth and Cloud Sync.',
      ],
      fixes: [
        'Persisted reader settings and restored reading positions reliably across sessions.',
        'Validated Android keystore decoding in CI and surfaced keytool errors cleanly.',
        'Streamlined docs landing page by removing heavy 3D canvas and unused assets.',
      ],
    ),
    ChangelogItem(
      version: '0.0.4',
      date: 'October 2026',
      title: "The Plagiarist's Page - 4",
      features: [
        'Real-Time Reactive Settings: Switches, sliders, and theme chips update instantly without backing out.',
        'Reader TOC Auto-Scroll: Opening the Table of Contents automatically scrolls to the active chapter.',
        'Reading Streak Restore: Spend 10,000 Coins from the Star Stream to repair broken streaks, or import historical streaks manually.',
        'Toggleable Epilogue Studio: Off by default and toggleable in Settings to keep navigation focused on reading.',
        'Polished 4th Wall & Default Large Cover Grid: Upgraded shield card, palette swatches, and large cover library view.',
      ],
      fixes: [
        'Removed legacy online catalog / OPDS dependencies for faster startup.',
        'Fixed subpage route rebuild desynchronization in settings categories.',
        'Resolved unreadable color contrast on 4th Wall shield chips.',
      ],
    ),
    ChangelogItem(
      version: '0.0.3',
      date: 'October 2026',
      title: "The Plagiarist's Page - 3",
      features: [
        'Epilogue Studio: Built-in EPUB 3.3 and EPUB 2 NCX authoring suite with Tri-Mode Chapter Editor (WYSIWYG, Markdown, Raw XHTML/CSS).',
        'Pre-Flight EPUB Linter & Spine Manager: Tag/XHTML/UUID validation with 1-click auto-repair and drag-and-drop chapter reordering.',
        'The 4th Wall Mode: System-wide Midnight Blue UI (#0A192F or custom hex) with Star Stream notifications.',
        'Sub-200ms JIT Reader Engine: Sliding-window loading for 500+ chapter epics.',
        'The Epilogue Grimoire & Update Checker: Searchable in-app manual and 1-tap GitHub Releases verification.',
      ],
      fixes: [
        'Updated Android build configuration (compileSdk 36) and isolated release workflows.',
      ],
    ),
    ChangelogItem(
      version: '0.0.2',
      date: 'October 2026',
      title: "The Plagiarist's Page - 2",
      features: [
        'Dynamic Theming Engine: Seamless switching across Paper Light, Sepia Warm, Slate Gray, and OLED Dark palettes.',
        'WebDAV Cloud Sync & JSON Snapshots: Two-way synchronization with Nextcloud/ownCloud and portable local backups.',
        'Rich EPUB CSS: Preserved embedded chapter styling, centered text, blockquotes, and drop caps.',
      ],
      fixes: [
        'Fixed bottom margin blanking on tall screen aspect ratios.',
        'Resolved chapter splitting HTML tag corruption.',
      ],
    ),
    ChangelogItem(
      version: '0.0.1',
      date: 'October 2026',
      title: "The Plagiarist's Page - 1",
      features: [
        'Star Stream Progression: 150+ canonical scenarios, constellation sponsorship, coins economy, modifiers, and fables.',
        'Touch-TUI & Retro Aesthetics: CRT scanline fragment shader and tactile haptics.',
        'Library Shelving: Reading, Completed, and Want to Read shelves with reading telemetry tracking.',
      ],
      fixes: [
        'Stabilized Android subproject plugin evaluation and AarMetadata compatibility.',
      ],
    ),
    ChangelogItem(
      version: '0.0.0',
      date: 'October 2026',
      title: 'Scenario #1 Proof of worth',
      features: [
        'Genesis Reader Engine: Dual continuous scroll and paginated reading modes with character budgeting.',
        'Core EPUB Parser: Initial local library import and chapter navigation.',
      ],
      fixes: [],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EpilogueTheme.background,
      appBar: AppBar(
        title: const Text('Update Changelog'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: changelogs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, index) => _ChangelogCard(item: changelogs[index]),
      ),
    );
  }
}

class _ChangelogCard extends StatelessWidget {
  final ChangelogItem item;

  const _ChangelogCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: EpilogueTheme.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: item.isLatest
                      ? EpilogueTheme.cyanAccent.withValues(alpha: 0.15)
                      : EpilogueTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.version,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: item.isLatest
                        ? EpilogueTheme.cyanAccent
                        : EpilogueTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                item.date,
                style: TextStyle(
                  fontSize: 12,
                  color: EpilogueTheme.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (item.isLatest)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: EpilogueTheme.greenAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'CURRENT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: EpilogueTheme.greenAccent,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: EpilogueTheme.textPrimary,
            ),
          ),
          if (item.features.isNotEmpty) ...[
            const SizedBox(height: 12),
            _ChangelogSection(
              icon: Icons.auto_awesome,
              label: 'NEW FEATURES & UPGRADES',
              accent: EpilogueTheme.cyanAccent,
              items: item.features,
            ),
          ],
          if (item.fixes.isNotEmpty) ...[
            const SizedBox(height: 10),
            _ChangelogSection(
              icon: Icons.build_circle,
              label: 'FIXES & OPTIMIZATIONS',
              accent: EpilogueTheme.greenAccent,
              items: item.fixes,
            ),
          ],
        ],
      ),
    );
  }
}

class _ChangelogSection extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final List<String> items;

  const _ChangelogSection({
    required this.icon,
    required this.label,
    required this.accent,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: accent),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final text in items)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '• ',
                  style: TextStyle(color: accent, fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: EpilogueTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
