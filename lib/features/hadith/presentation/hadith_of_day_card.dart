import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/section_card.dart';
import '../../settings/presentation/settings_providers.dart';
import 'hadith_providers.dart';

/// Hadith of the Day: a deterministic daily pick from the HadeethEnc
/// selected narrations (changes each day, same for every user on a date),
/// with Arabic + translation in the UI language and source credit.
class HadithOfDayCard extends ConsumerWidget {
  const HadithOfDayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(hadeethOfDayProvider).value;
    if (entry == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final language = settings.localeCode;
    final translation = entry.matnFor(language);
    final isRtlTranslation = language == 'ur';

    return SectionCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: AppRadii.cardBorderRadius,
        onTap: () => context.push('/hadith/selected/${entry.hadeethEncId}'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.favorite_border,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.hadithOfTheDayTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  Text(
                    DateTime.now().toLocal().toString().split(' ').first,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  entry.matnAr,
                  textAlign: TextAlign.right,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: settings.arabicFontSize * 0.8,
                    height: 1.9,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (translation != null && translation.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Directionality(
                  textDirection: isRtlTranslation
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: Text(
                    translation,
                    textAlign: isRtlTranslation
                        ? TextAlign.right
                        : TextAlign.left,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: settings.translationFontSize,
                      height: 1.55,
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.85,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Text(
                'HadeethEnc.com',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
