import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/section_card.dart';
import '../../settings/presentation/settings_providers.dart';
import '../data/prayer_service.dart';
import 'prayer_providers.dart';

/// Today's prayer times for the saved location, with next-prayer
/// countdown (offline calculation via adhan_dart).
class PrayerTimesCard extends ConsumerStatefulWidget {
  const PrayerTimesCard({super.key});

  @override
  ConsumerState<PrayerTimesCard> createState() => _PrayerTimesCardState();
}

class _PrayerTimesCardState extends ConsumerState<PrayerTimesCard> {
  Timer? _timer;
  DateTime _now = DateTime.now();
  bool _fetching = false;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchLocation() async {
    setState(() {
      _fetching = true;
      _errorKey = null;
    });
    final result = await fetchAndSaveLocation(ref);
    if (!mounted) return;
    setState(() {
      _fetching = false;
      _errorKey = result.isGranted ? null : result.status.name;
      _now = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.prayerTimesTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              if (settings.hasLocation) ...[
                IconButton(
                  icon: const Icon(Icons.my_location),
                  tooltip: l10n.useMyLocation,
                  onPressed: _fetching ? null : _fetchLocation,
                ),
                IconButton(
                  icon: const Icon(Icons.tune),
                  tooltip: l10n.prayerMethodLabel,
                  onPressed: _showSettingsDialog,
                ),
              ],
            ],
          ),
          if (!settings.hasLocation)
            _NoLocationBody(
              fetching: _fetching,
              errorKey: _errorKey,
              onEnable: _fetchLocation,
            )
          else
            _TimesBody(settings: settings, now: _now),
        ],
      ),
    );
  }

  Future<void> _showSettingsDialog() async {
    final l10n = context.l10n;
    final settings = ref.read(appSettingsProvider);
    var method = settings.prayerMethod;
    var madhab = settings.madhab;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.prayerMethodLabel),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RadioGroup<String>(
                  groupValue: method,
                  onChanged: (value) =>
                      setDialogState(() => method = value ?? method),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (key, label) in PrayerService.methodOptions)
                        RadioListTile<String>(value: key, title: Text(label)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.madhabLabel,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'hanafi',
                      label: Text(l10n.madhabHanafi),
                    ),
                    ButtonSegment(
                      value: 'shafi',
                      label: Text(l10n.madhabShafi),
                    ),
                  ],
                  selected: {madhab},
                  onSelectionChanged: (selected) =>
                      setDialogState(() => madhab = selected.first),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.close),
            ),
            FilledButton(
              onPressed: () async {
                final notifier = ref.read(appSettingsProvider.notifier);
                await notifier.setPrayerMethod(method);
                await notifier.setMadhab(madhab);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: Text(l10n.saveNote),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoLocationBody extends StatelessWidget {
  const _NoLocationBody({
    required this.fetching,
    required this.errorKey,
    required this.onEnable,
  });

  final bool fetching;
  final String? errorKey;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final message = switch (errorKey) {
      'denied' => l10n.locationPermissionDenied,
      'deniedForever' => l10n.locationPermissionDeniedForever,
      'serviceDisabled' => l10n.locationServiceDisabled,
      _ => l10n.locationPrompt,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.icon(
          onPressed: fetching ? null : onEnable,
          icon: fetching
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location),
          label: Text(l10n.useMyLocation),
        ),
      ],
    );
  }
}

class _TimesBody extends StatelessWidget {
  const _TimesBody({required this.settings, required this.now});

  final dynamic settings;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final day = PrayerService.compute(
      latitude: settings.latitude as double,
      longitude: settings.longitude as double,
      dateLocal: now,
      methodKey: settings.prayerMethod as String,
      madhabKey: settings.madhab as String,
      now: now,
    );
    final until = day.untilNext(now);
    final untilText = until.isNegative
        ? ''
        : '${until.inHours}h ${until.inMinutes % 60}m';

    String labelFor(String key) => switch (key) {
      'fajr' => l10n.prayerFajr,
      'sunrise' => l10n.prayerSunrise,
      'dhuhr' => l10n.prayerDhuhr,
      'asr' => l10n.prayerAsr,
      'maghrib' => l10n.prayerMaghrib,
      _ => l10n.prayerIsha,
    };

    String formatTime(DateTime t) {
      final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
      final ampm = t.hour < 12 ? 'AM' : 'PM';
      final minute = t.minute.toString().padLeft(2, '0');
      return '$hour12:$minute $ampm';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${labelFor(day.nextKey)} · $untilText',
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.secondary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Wrap (not horizontal scroll) so all six times are visible at once.
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (key, time) in day.ordered)
              SizedBox(
                width: 76,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.sm,
                    horizontal: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: key == day.nextKey
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: AppRadii.cardBorderRadius,
                    border: key == day.currentKey
                        ? Border.all(
                            color: theme.colorScheme.secondary,
                            width: 2,
                          )
                        : null,
                  ),
                  child: Column(
                    children: [
                      Text(
                        labelFor(key),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: key == day.nextKey
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurface.withValues(
                                  alpha: 0.7,
                                ),
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        formatTime(time),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: key == day.nextKey
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${settings.latitude.toStringAsFixed(2)}, '
          '${settings.longitude.toStringAsFixed(2)}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}
