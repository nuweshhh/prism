import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/update_service.dart';
import '../services/widget_service.dart';
import '../state/prism_store.dart';
import '../theme/prism_theme.dart';
import '../widgets/liquid_glass.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});
  final PrismStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checkingUpdate = false;
  String? _updateStatus;

  Future<void> _exportBackup() async {
    final jsonStr = widget.store.exportToJson();
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/prism_backup.json');
      await file.writeAsString(jsonStr);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Prism Attendance & Routine Backup',
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: jsonStr));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup JSON copied to clipboard.')),
        );
      }
    }
  }

  Future<void> _importBackupDialog() async {
    final ctrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final p = ctx.prism;
        return Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
          ),
          child: GlassSurface(
            tier: GlassTier.elevated,
            borderRadius: 28,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Import Backup JSON',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Paste the contents of your exported prism_backup.json file.',
                  style: TextStyle(fontSize: 12, color: p.textMuted),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: ctrl,
                  maxLines: 6,
                  decoration: InputDecoration(
                    hintText: '{"version": 1, ...}',
                    filled: true,
                    fillColor:
                    p.glassTint.withValues(alpha: p.isDark ? 0.05 : 0.45),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: GlassPillButton(
                    isActive: true,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    onTap: () async {
                      final ok =
                      await widget.store.importFromJson(ctrl.text.trim());
                      if (!ctx.mounted) return;
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ok
                              ? 'Backup restored successfully.'
                              : 'Invalid backup JSON.'),
                        ),
                      );
                    },
                    child: Center(
                      child: Text(
                        'Restore Data',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _checkUpdates() async {
    setState(() {
      _checkingUpdate = true;
      _updateStatus = null;
    });
    final info = await UpdateService.checkForUpdate();
    if (!mounted) return;
    setState(() => _checkingUpdate = false);

    if (info == null) {
      setState(() => _updateStatus = 'Could not reach GitHub. Check connection.');
      return;
    }

    if (info.hasUpdate) {
      setState(() => _updateStatus =
      'New version v${info.latestVersion} available (current v${info.currentVersion})');
      final uri = Uri.parse(info.releaseUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } else {
      setState(() =>
      _updateStatus = 'You are up to date (v${info.currentVersion}).');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final p = context.prism;
        final s = widget.store.settings;

        return Scaffold(
          body: AmbientBackground(
            child: SafeArea(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                children: [
                  // Header
                  Row(
                    children: [
                      GlassPillButton(
                        onTap: () => Navigator.pop(context),
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.chevron_left_rounded,
                            size: 22, color: p.textPrimary),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        'Settings',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ── APPEARANCE ─────────────────────────────────────────────
                  _SectionLabel('APPEARANCE'),
                  GlassSurface(
                    tier: GlassTier.card,
                    borderRadius: 24,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Dark Mode',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            s.isDarkMode
                                ? 'Deep Liquid Glass atmosphere'
                                : 'Frosted daylight glass',
                            style: TextStyle(fontSize: 12, color: p.textMuted),
                          ),
                          value: s.isDarkMode,
                          onChanged: (v) => widget.store
                              .updateSettings(s.copyWith(isDarkMode: v)),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Theme Preset',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.textSecondary),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: PrismThemePreset.values.map((preset) {
                            final active = preset == s.themePreset;
                            return GlassPillButton(
                              isActive: active,
                              onTap: () => widget.store.updateSettings(
                                s.copyWith(themePreset: preset),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 13, vertical: 8),
                              child: Text(
                                preset.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: active
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: active
                                      ? p.textPrimary
                                      : p.textSecondary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── HOME SCREEN WIDGETS ────────────────────────────────────
                  _SectionLabel('HOME SCREEN WIDGETS'),
                  GlassSurface(
                    tier: GlassTier.card,
                    borderRadius: 24,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add to Home Screen',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _WidgetPinRow(
                          icon: Icons.view_agenda_rounded,
                          title: 'Daily Routine',
                          subtitle: "Today's classes with quick P/A buttons",
                          onAdd: () => WidgetService.pinWidget(
                              WidgetService.dailyProvider),
                        ),
                        const SizedBox(height: 8),
                        _WidgetPinRow(
                          icon: Icons.checklist_rounded,
                          title: 'Upcoming Deadlines',
                          subtitle: 'Offline tasks & reminders',
                          onAdd: () => WidgetService.pinWidget(
                              WidgetService.tasksProvider),
                        ),
                        const SizedBox(height: 8),
                        _WidgetPinRow(
                          icon: Icons.grid_view_rounded,
                          title: 'Weekly Timetable',
                          subtitle: 'Live color-coded week grid',
                          onAdd: () => WidgetService.pinWidget(
                              WidgetService.weeklyProvider),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Widget Theme',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ('follow', 'Follow App'),
                            ('dark', 'Always Dark'),
                            ('transparent', 'Transparent'),
                          ].map((entry) {
                            final active = s.widgetTheme == entry.$1;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                    right: entry.$1 == 'transparent' ? 0 : 8),
                                child: GlassPillButton(
                                  isActive: active,
                                  onTap: () => widget.store.updateSettings(
                                    s.copyWith(widgetTheme: entry.$1),
                                  ),
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 9),
                                  child: Center(
                                    child: Text(
                                      entry.$2,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: active
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: active
                                            ? p.textPrimary
                                            : p.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Include Saturday in Weekly Table',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            'Always show Mon–Sat rows in widget',
                            style: TextStyle(fontSize: 12, color: p.textMuted),
                          ),
                          value: s.includeSaturdayInWidget,
                          onChanged: (v) => widget.store.updateSettings(
                            s.copyWith(includeSaturdayInWidget: v),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: GlassPillButton(
                            isActive: true,
                            onTap: () async {
                              await WidgetService.syncAll(widget.store);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('All widgets refreshed.')),
                                );
                              }
                            },
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.widgets_rounded,
                                    size: 17, color: p.accent),
                                const SizedBox(width: 8),
                                Text(
                                  'Force Refresh All Widgets',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── DATA BACKUP ────────────────────────────────────────────
                  _SectionLabel('BACKUP & RESTORE'),
                  GlassSurface(
                    tier: GlassTier.card,
                    borderRadius: 24,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: GlassPillButton(
                            onTap: _exportBackup,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.upload_file_rounded,
                                    size: 17, color: p.accent),
                                const SizedBox(width: 7),
                                Text(
                                  'Export Data',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GlassPillButton(
                            onTap: _importBackupDialog,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.download_rounded,
                                    size: 17, color: p.accent),
                                const SizedBox(width: 7),
                                Text(
                                  'Import Data',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── APP UPDATES ────────────────────────────────────────────
                  _SectionLabel('APP UPDATES'),
                  GlassSurface(
                    tier: GlassTier.card,
                    borderRadius: 24,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Auto-Check for Updates',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            'Checks github.com/nuweshhh/prism on launch',
                            style: TextStyle(fontSize: 12, color: p.textMuted),
                          ),
                          value: s.autoCheckUpdates,
                          onChanged: (v) => widget.store.updateSettings(
                            s.copyWith(autoCheckUpdates: v),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: GlassPillButton(
                            isActive: true,
                            onTap: _checkingUpdate ? null : _checkUpdates,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: Text(
                                _checkingUpdate
                                    ? 'Checking GitHub...'
                                    : 'Check for Updates',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (_updateStatus != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _updateStatus!,
                            style: TextStyle(
                                fontSize: 12, color: p.textSecondary),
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
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: context.prism.textMuted,
        ),
      ),
    );
  }
}

class _WidgetPinRow extends StatelessWidget {
  const _WidgetPinRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onAdd,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final p = context.prism;
    return GlassSurface(
      tier: GlassTier.subtle,
      borderRadius: 18,
      enableBlur: false,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          Icon(icon, size: 20, color: p.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11.5, color: p.textMuted),
                ),
              ],
            ),
          ),
          GlassPillButton(
            isActive: true,
            onTap: onAdd,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Text(
              'Add',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: p.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}