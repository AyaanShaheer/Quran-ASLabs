import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/configuration/app_config.dart';
import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/section_card.dart';
import '../../audio/data/reciter_catalog.dart';
import '../../audio/presentation/audio_providers.dart';
import 'settings_providers.dart';

/// More / Settings tab. Theme, language, font sizes, daily goal and
/// translation choice are functional and persisted locally; reciter stays
/// disabled until an audio licence is verified.
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            l10n.appearance,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.theme, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<String>(
                  // Four segments: no selected check icon (highlight alone
                  // indicates selection) so labels fit on one line in LTR
                  // and RTL — M6 device QA finding ('Syst/em' wrap).
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 13)),
                  ),
                  segments: [
                    ButtonSegment(
                      value: 'system',
                      label: Text(l10n.themeSystem),
                    ),
                    ButtonSegment(value: 'light', label: Text(l10n.themeLight)),
                    ButtonSegment(value: 'dark', label: Text(l10n.themeDark)),
                    ButtonSegment(value: 'warm', label: Text(l10n.warmTheme)),
                  ],
                  selected: {
                    settings.isWarmTheme ? 'warm' : settings.themeMode.name,
                  },
                  onSelectionChanged: (selected) async {
                    final value = selected.first;
                    if (value == 'warm') {
                      await notifier.setWarmTheme(true);
                    } else {
                      await notifier.setWarmTheme(false);
                      await notifier.setThemeMode(
                        ThemeMode.values.firstWhere(
                          (m) => m.name == value,
                          orElse: () => ThemeMode.system,
                        ),
                      );
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(l10n.language, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ur', label: Text('اردو')),
                  ],
                  selected: {settings.localeCode},
                  onSelectionChanged: (selected) =>
                      notifier.setLocaleCode(selected.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          Text(
            l10n.readingPreferences,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(l10n.arabicFontSize)),
                    Text(settings.arabicFontSize.toStringAsFixed(0)),
                  ],
                ),
                Slider(
                  value: settings.arabicFontSize,
                  min: 18,
                  max: 56,
                  divisions: 38,
                  onChanged: notifier.setArabicFontSize,
                ),
                Row(
                  children: [
                    Expanded(child: Text(l10n.translationFontSize)),
                    Text(settings.translationFontSize.toStringAsFixed(0)),
                  ],
                ),
                Slider(
                  value: settings.translationFontSize,
                  min: 12,
                  max: 28,
                  divisions: 32,
                  onChanged: notifier.setTranslationFontSize,
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${l10n.dailyGoalLabel} '
                        '(${settings.dailyGoalAyahs} ${l10n.ayahsPerDay})',
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      tooltip: l10n.dailyGoalLabel,
                      onPressed: settings.dailyGoalAyahs > 0
                          ? () => notifier.setDailyGoalAyahs(
                              settings.dailyGoalAyahs - 1,
                            )
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      tooltip: l10n.dailyGoalLabel,
                      onPressed: () => notifier.setDailyGoalAyahs(
                        settings.dailyGoalAyahs + 1,
                      ),
                    ),
                  ],
                ),
                const Divider(),
                Text(l10n.translation, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'en',
                      label: Text(l10n.translationEnglishLabel),
                    ),
                    ButtonSegment(
                      value: 'ur',
                      label: Text(l10n.translationUrduLabel),
                    ),
                  ],
                  selected: {settings.selectedTranslationCode},
                  onSelectionChanged: (selected) =>
                      notifier.setSelectedTranslationCode(selected.first),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  settings.selectedTranslationCode == 'ur'
                      ? 'Fateh Muhammad Jalandhry (اردو)'
                      : 'Saheeh International (English)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.66),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.headphones_outlined),
                  title: Text(l10n.reciter),
                  subtitle: Text(
                    '${ref.watch(selectedReciterProvider).englishName} · '
                    '${ref.watch(selectedReciterProvider).nativeName}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showReciterPicker(context, ref),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.arabicOnlyReading),
                  value: settings.arabicOnlyReading,
                  onChanged: notifier.setArabicOnlyReading,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          SectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.fact_check_outlined),
                  title: Text(l10n.contentSources),
                  onTap: () => _showContentSources(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l10n.privacyPolicy),
                  onTap: () => _showPrivacy(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: Text(l10n.reportError),
                  onTap: () => _showReportError(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.about),
                  subtitle: Text(
                    '${AppConfig.appName} — ${l10n.version} ${AppConfig.appVersion}',
                  ),
                  onTap: () => _showAbout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showReciterPicker(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selectedId = ref.read(selectedReciterProvider).identifier;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.selectReciter),
        content: SizedBox(
          width: double.maxFinite,
          child: RadioGroup<String>(
            groupValue: selectedId,
            onChanged: (value) async {
              if (value != null) {
                await ref
                    .read(appSettingsProvider.notifier)
                    .setSelectedReciterId(value);
              }
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final reciter in ReciterCatalog.reciters)
                  RadioListTile<String>(
                    value: reciter.identifier,
                    title: Text(reciter.englishName),
                    subtitle: Text(
                      '${reciter.nativeName} · ${reciter.bitrate} kbps',
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _showContentSources(BuildContext context) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.contentSources),
        content: const SingleChildScrollView(
          child: Text(
            'Arabic Quran text\n'
            'Tanzil Project — Uthmani text v1.1 (tanzil-uthmani-1.1)\n'
            'License: Creative Commons Attribution 3.0. Verbatim copies '
            'only; changing the text is not allowed. Source clearly '
            'indicated with link to tanzil.net; copyright notice is '
            'included in the bundled dataset (Licence notice).\n\n'
            'English translation\n'
            'Saheeh International (edition en.sahih)\n\n'
            'Urdu translation\n'
            'Fateh Muhammad Jalandhry (edition ur.jalandhry)\n\n'
            'Translations are used under the Tanzil Translations Terms of '
            'Use (non-commercial use; credit the translator). Translation '
            'data was obtained via the AlQuran Cloud API '
            '(api.alquran.cloud); the Arabic text was cross-checked '
            'against its independent Uthmani edition.\n\n'
            'Hadith collections (Arabic only)\n'
            'Sahih al-Bukhari and Sahih Muslim — Open-Hadith-Data '
            'project (github.com/mhashim6/Open-Hadith-Data), database '
            'under ODbL 1.0, contents under DbCL 1.0. This app\'s bundled '
            'hadith dataset is a derivative database offered under '
            'ODbL 1.0 (see the hadith licence notice). Numbering is the '
            'source\'s own sequential numbering, stated on each narration. '
            'No translations or gradings are included yet: no '
            'redistributable translation source has been verified.\n\n'
            'Recitation audio\n'
            'Streamed/downloaded from the Islamic Network CDN '
            '(cdn.islamic.network) at published bitrates; copyright '
            'remains with each reciter/estate.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => _openUrl('https://tanzil.net/'),
            child: Text(l10n.openSource),
          ),
          TextButton(
            onPressed: () => _showLicenseNotice(
              context,
              'assets/data/quran-tanzil-1.1/LICENSE_NOTICE.txt',
            ),
            child: Text(l10n.licenseNoticeTitle),
          ),
          TextButton(
            onPressed: () => _showLicenseNotice(
              context,
              'assets/data/hadith-odbl/LICENSE_NOTICE.txt',
            ),
            child: const Text('Hadith licence (ODbL)'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _showLicenseNotice(
    BuildContext context,
    String assetPath,
  ) async {
    final l10n = context.l10n;
    final notice = await rootBundle.loadString(assetPath);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.licenseNoticeTitle),
        content: SingleChildScrollView(child: SelectableText(notice)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _showPrivacy(BuildContext context) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.privacyPolicy),
        content: const SingleChildScrollView(
          child: Text(
            'This app works entirely on your device.\n\n'
            '• No account, no sign-in\n'
            '• No advertisements, no tracking, no analytics\n'
            '• Bookmarks, notes, reading progress and settings are stored '
            'only on this device and are never transmitted\n'
            '• No unnecessary permissions are requested\n\n'
            'A full privacy policy page will be published with the first '
            'public release.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _showReportError(BuildContext context) async {
    final l10n = context.l10n;
    final diagnostics =
        '${AppConfig.appName} ${AppConfig.appVersion} · '
        'platform: ${Theme.of(context).platform.name}';
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.reportError),
        content: SingleChildScrollView(
          child: Text(
            'There is no backend in this version, so reports are not sent '
            'automatically.\n\n'
            'Please note the surah/ayah or hadith reference and the problem, '
            'and include these details:\n\n$diagnostics',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: diagnostics));
            },
            child: const Text('Copy version'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<void> _showAbout(BuildContext context) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppConfig.appName),
        content: SingleChildScrollView(
          child: Text(
            '${l10n.version} ${AppConfig.appVersion}\n\n'
            '${l10n.welcomeSubtitle}\n\n'
            'Free to use. Offline-first. No account, no ads, no tracking.\n'
            'Religious content is shown only from verified, licensed '
            'datasets with their sources cited.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}
