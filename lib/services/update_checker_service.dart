import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum UpdateStatus {
  upToDate,
  updateAvailable,
  error,
}

class UpdateCheckResult {
  final UpdateStatus status;
  final String currentVersion;
  final String latestVersion;
  final String releaseNotes;
  final String? downloadUrl;
  final String? releasePageUrl;
  final String? errorMessage;

  const UpdateCheckResult({
    required this.status,
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseNotes,
    this.downloadUrl,
    this.releasePageUrl,
    this.errorMessage,
  });
}

class UpdateCheckerService {
  static const String currentVersion = '2.0.5+2205';
  static const String currentSemantic = '2.0.5';
  static const String repoOwner = 'EtherealInsanity';
  static const String repoName = 'Epilogue';
  static const String _lastCheckKey = 'last_update_check_ms';
  static const String _skippedVersionKey = 'skipped_update_version';
  static const Duration _checkCooldown = Duration(hours: 24);

  /// Runs a silent update check at most once per 24h, returning a result only
  /// when a newer, unskipped release is available.
  static Future<UpdateCheckResult?> maybeCheckForUpdates() async {
    final prefs = await SharedPreferences.getInstance();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final lastMs = prefs.getInt(_lastCheckKey) ?? 0;
    if (nowMs - lastMs < _checkCooldown.inMilliseconds) return null;

    await prefs.setInt(_lastCheckKey, nowMs);
    final res = await checkForUpdates();
    if (res.status != UpdateStatus.updateAvailable) return null;

    final skipped = prefs.getString(_skippedVersionKey);
    if (skipped == res.latestVersion) return null;
    return res;
  }

  static Future<void> skipVersion(String version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_skippedVersionKey, version);
  }

  static const MethodChannel _updaterChannel = MethodChannel('com.epilogue.read/app_updater');

  /// Downloads an APK to the temp cache directory and launches the Android installer.
  static Future<void> downloadAndInstallAndroidApk(
    String url,
    void Function(double? progress) onProgress,
  ) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/epilogue_update.apk');
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set('User-Agent', 'Epilogue-App/$currentVersion');
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final total = response.contentLength;
      int received = 0;
      final sink = file.openWrite();
      await for (final chunk in response) {
        sink.add(chunk);
        received += chunk.length;
        onProgress(total > 0 ? received / total : null);
      }
      await sink.close();
      await _updaterChannel.invokeMethod('installApk', {'path': file.path});
    } finally {
      client.close();
    }
  }

  static Future<UpdateCheckResult> checkForUpdates() async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);

    const defaultReleaseUrl = 'https://github.com/$repoOwner/$repoName/releases';

    try {
      final request = await client.getUrl(
        Uri.parse('https://api.github.com/repos/$repoOwner/$repoName/releases/latest'),
      );
      request.headers.set('User-Agent', 'Epilogue-App/$currentVersion');
      request.headers.set('Accept', 'application/vnd.github.v3+json');

      final response = await request.close();
      if (response.statusCode == 200) {
        final body = await response.transform(utf8.decoder).join();
        final json = jsonDecode(body) as Map<String, dynamic>;

        final tagName = (json['tag_name'] as String? ?? 'v1.0.0').replaceAll('v', '').trim();
        final bodyText = json['body'] as String? ?? 'No release notes provided.';
        final htmlUrl = json['html_url'] as String? ?? defaultReleaseUrl;

        // Find primary download URL based on target platform
        String? directAssetUrl;
        if (json['assets'] is List) {
          final assets = json['assets'] as List;
          for (final a in assets) {
            if (a is Map<String, dynamic>) {
              final name = (a['name'] as String? ?? '').toLowerCase();
              final dl = a['browser_download_url'] as String?;
              if (dl == null) continue;

              if (Platform.isWindows && (name.endsWith('.zip') || name.endsWith('.exe')) && name.contains('windows')) {
                directAssetUrl = dl;
                break;
              } else if (Platform.isLinux && (name.endsWith('.tar.gz') || name.endsWith('.zip')) && name.contains('linux')) {
                directAssetUrl = dl;
                break;
              } else if (Platform.isAndroid && name.endsWith('.apk')) {
                directAssetUrl ??= dl;
                if (name.contains('arm64') || name.contains('universal')) {
                  directAssetUrl = dl;
                  break;
                }
              }
            }
          }
        }

        final isNewer = _compareVersions(tagName, currentSemantic) > 0;

        return UpdateCheckResult(
          status: isNewer ? UpdateStatus.updateAvailable : UpdateStatus.upToDate,
          currentVersion: currentVersion,
          latestVersion: tagName,
          releaseNotes: bodyText,
          downloadUrl: directAssetUrl ?? htmlUrl,
          releasePageUrl: htmlUrl,
        );
      } else if (response.statusCode == 404) {
        return const UpdateCheckResult(
          status: UpdateStatus.upToDate,
          currentVersion: currentVersion,
          latestVersion: currentSemantic,
          releaseNotes: 'You are running the latest official build of Epilogue.',
          downloadUrl: defaultReleaseUrl,
          releasePageUrl: defaultReleaseUrl,
        );
      } else if (response.statusCode == 403) {
        return const UpdateCheckResult(
          status: UpdateStatus.error,
          currentVersion: currentVersion,
          latestVersion: currentSemantic,
          releaseNotes: '',
          downloadUrl: defaultReleaseUrl,
          releasePageUrl: defaultReleaseUrl,
          errorMessage: 'GitHub API rate limit exceeded. You can check releases directly on GitHub.',
        );
      } else {
        return UpdateCheckResult(
          status: UpdateStatus.error,
          currentVersion: currentVersion,
          latestVersion: currentSemantic,
          releaseNotes: '',
          downloadUrl: defaultReleaseUrl,
          releasePageUrl: defaultReleaseUrl,
          errorMessage: 'HTTP ${response.statusCode}: Unable to reach release server.',
        );
      }
    } catch (e) {
      return UpdateCheckResult(
        status: UpdateStatus.error,
        currentVersion: currentVersion,
        latestVersion: currentSemantic,
        releaseNotes: '',
        downloadUrl: defaultReleaseUrl,
        releasePageUrl: defaultReleaseUrl,
        errorMessage: 'Network error: Please check your internet connection ($e)',
      );
    } finally {
      client.close();
    }
  }

  static int _compareVersions(String v1, String v2) {
    final p1 = v1.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final p2 = v2.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    for (int i = 0; i < 3; i++) {
      final val1 = i < p1.length ? p1[i] : 0;
      final val2 = i < p2.length ? p2[i] : 0;
      if (val1 > val2) return 1;
      if (val1 < val2) return -1;
    }
    return 0;
  }
}
