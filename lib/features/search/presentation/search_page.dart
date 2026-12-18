import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/search_hit.dart';
import 'search_providers.dart';

/// Deterministic on-device search over the local dataset (FTS5 with LIKE
/// fallback — see SearchRepository). Quran scope is live in Milestone 3;
/// Hadith scope activates with the Hadith library in Milestone 4.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  String _query = '';
  int _scope = 0; // 0 = Quran, 1 = Hadith
  Timer? _debounce;
  Future<List<SearchHit>>? _future;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _runSearch(String value) {
    _query = value;
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      setState(() => _future = null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      final language = ref.read(appSettingsProvider).selectedTranslationCode;
      setState(() {
        _future = ref
            .read(searchRepositoryProvider)
            .search(
              value.trim(),
              kind: _scope == 0 ? 'ayah' : 'hadith',
              languageCode: language,
            );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.search)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                hintText: l10n.searchQuranHint,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: AppRadii.cardBorderRadius,
                ),
              ),
              onChanged: _runSearch,
              onSubmitted: (value) {
                _debounce?.cancel();
                final language = ref
                    .read(appSettingsProvider)
                    .selectedTranslationCode;
                setState(() {
                  _future = ref
                      .read(searchRepositoryProvider)
                      .search(
                        value.trim(),
                        kind: _scope == 0 ? 'ayah' : 'hadith',
                        languageCode: language,
                      );
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 0, label: Text(l10n.searchScopeQuran)),
                ButtonSegment(value: 1, label: Text(l10n.searchScopeHadith)),
              ],
              selected: {_scope},
              onSelectionChanged: (selected) {
                setState(() => _scope = selected.first);
                if (_query.trim().isNotEmpty) _runSearch(_query);
              },
            ),
          ),
          Expanded(child: _buildBody(l10n)),
        ],
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    final future = _future;
    if (future == null) {
      return EmptyState(
        icon: Icons.search,
        title: l10n.search,
        message: l10n.tapToSearchHint,
      );
    }
    return FutureBuilder<List<SearchHit>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return EmptyState(
            icon: Icons.error_outline,
            title: l10n.dataLoadError,
            message: '${snapshot.error}',
          );
        }
        final hits = snapshot.data ?? const [];
        if (hits.isEmpty) {
          return EmptyState(
            icon: Icons.search_off,
            title: l10n.search,
            message: l10n.noResultsFound,
          );
        }
        return ListView.builder(
          itemCount: hits.length,
          itemBuilder: (context, index) {
            final hit = hits[index];
            final snippet = hit.translationText ?? hit.arabicText ?? '';
            return ListTile(
              leading: Icon(
                hit.kind == 'ayah'
                    ? Icons.menu_book_outlined
                    : Icons.library_books_outlined,
              ),
              title: Text(hit.reference),
              subtitle: Text(
                snippet,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: hit.kind == 'ayah' && hit.surahNumber != null
                  ? () => context.push(
                      '/quran/surah/${hit.surahNumber}?ayah=${hit.ayahNumber}',
                    )
                  : hit.kind == 'hadith' && hit.narrationId != null
                  ? () => context.push('/hadith/narration/${hit.narrationId}')
                  : hit.kind == 'selected' && hit.hadeethEncId != null
                  ? () => context.push('/hadith/selected/${hit.hadeethEncId}')
                  : null,
            );
          },
        );
      },
    );
  }
}
