import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

class UpdateInfo {
  const UpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.hasUpdate,
    required this.releaseUrl,
    this.releaseNotes = '',
  });

  final String currentVersion;
  final String latestVersion;
  final bool hasUpdate;
  final String releaseUrl;
  final String releaseNotes;
}

class UpdateService {
  static const String repoOwner = 'nuweshhh';
  static const String repoName = 'prism';

  static Future<UpdateInfo?> checkForUpdate() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final current = info.version;

      final uri = Uri.parse(
        'https://api.github.com/repos/$repoOwner/$repoName/releases/latest',
      );
      final res = await http.get(
        uri,
        headers: {'Accept': 'application/vnd.github+json'},
      ).timeout(const Duration(seconds: 8));

      if (res.statusCode != 200) {
        return UpdateInfo(
          currentVersion: current,
          latestVersion: current,
          hasUpdate: false,
          releaseUrl: 'https://github.com/$repoOwner/$repoName/releases',
        );
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final rawTag = (data['tag_name'] as String? ?? current).trim();
      final latest = rawTag.startsWith('v') ? rawTag.substring(1) : rawTag;
      final url = (data['html_url'] as String?) ??
          'https://github.com/$repoOwner/$repoName/releases';
      final notes = (data['body'] as String?) ?? '';

      return UpdateInfo(
        currentVersion: current,
        latestVersion: latest,
        hasUpdate: _isNewer(latest, current),
        releaseUrl: url,
        releaseNotes: notes,
      );
    } catch (_) {
      return null;
    }
  }

  static bool _isNewer(String latest, String current) {
    final l = latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final c = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final len = l.length > c.length ? l.length : c.length;
    for (var i = 0; i < len; i++) {
      final lv = i < l.length ? l[i] : 0;
      final cv = i < c.length ? c[i] : 0;
      if (lv > cv) return true;
      if (lv < cv) return false;
    }
    return false;
  }
}