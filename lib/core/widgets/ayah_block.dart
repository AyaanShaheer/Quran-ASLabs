import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';

/// One ayah in the reader: Arabic (primary, RTL), translation, reference,
/// and per-ayah actions. Display text is always the unmodified source text.
class AyahBlock extends StatelessWidget {
  const AyahBlock({
    super.key,
    required this.arabicText,
    required this.translationText,
    required this.reference,
    required this.arabicFontSize,
    required this.translationFontSize,
    required this.isBookmarked,
    required this.isMarkedRead,
    required this.hasNote,
    required this.onBookmark,
    required this.onToggleMarkedRead,
    required this.onNote,
    required this.onShare,
    this.juzNumber,
    this.translationIsRtl = false,
    this.onPlayAudio,
    this.isAudioPlaying = false,
  });

  final String arabicText;
  final String? translationText;
  final String reference;
  final int? juzNumber;
  final double arabicFontSize;
  final double translationFontSize;
  final bool isBookmarked;
  final bool isMarkedRead;
  final bool hasNote;
  final bool translationIsRtl;
  final VoidCallback? onPlayAudio;
  final bool isAudioPlaying;
  final VoidCallback onBookmark;
  final VoidCallback onToggleMarkedRead;
  final VoidCallback onNote;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Chip(
                label: Text(reference),
                visualDensity: VisualDensity.compact,
              ),
              if (juzNumber != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Chip(
                  label: Text('Juz $juzNumber'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: isBookmarked ? theme.colorScheme.secondary : null,
                ),
                tooltip: 'Bookmark',
                onPressed: onBookmark,
              ),
              IconButton(
                icon: Icon(
                  isMarkedRead
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                  color: isMarkedRead ? theme.colorScheme.primary : null,
                ),
                tooltip: 'Mark as read',
                onPressed: onToggleMarkedRead,
              ),
              IconButton(
                icon: Icon(
                  hasNote ? Icons.sticky_note_2 : Icons.sticky_note_2_outlined,
                  color: hasNote ? theme.colorScheme.secondary : null,
                ),
                tooltip: 'Note',
                onPressed: onNote,
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: 'Share',
                onPressed: onShare,
              ),
              IconButton(
                icon: Icon(
                  isAudioPlaying
                      ? Icons.pause_circle
                      : Icons.play_circle_outline,
                  color: isAudioPlaying ? theme.colorScheme.primary : null,
                ),
                tooltip: 'Play ayah',
                onPressed: onPlayAudio,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              arabicText,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: arabicFontSize,
                height: 1.9,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          if (translationText != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Directionality(
              textDirection: translationIsRtl
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: Text(
                translationText!,
                textAlign: translationIsRtl ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  fontSize: translationFontSize,
                  height: 1.55,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Divider(color: theme.colorScheme.outline.withValues(alpha: 0.5)),
        ],
      ),
    );
  }
}
