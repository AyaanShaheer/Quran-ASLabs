import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/hadith_models.dart';
import 'hadith_providers.dart';

/// One collection as a flat, paginated narration sequence in the source's
/// own numbering (the current source provides no book/chapter structure —
/// none is fabricated).
class HadithCollectionPage extends ConsumerStatefulWidget {
  const HadithCollectionPage({super.key, required this.collectionId});

  final int collectionId;

  @override
  ConsumerState<HadithCollectionPage> createState() =>
      _HadithCollectionPageState();
}

class _HadithCollectionPageState extends ConsumerState<HadithCollectionPage> {
  static const _pageSize = 50;

  final List<HadithNarrationEntry> _items = [];
  bool _loading = false;
  bool _hasMore = true;
  String _query = '';
  List<HadithNarrationEntry>? _searchResults;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMore());
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    final repo = ref.read(hadithRepositoryProvider);
    final page = await repo.narrationsPage(
      widget.collectionId,
      offset: _items.length,
      limit: _pageSize,
    );
    if (!mounted) return;
    setState(() {
      _items.addAll(page);
      _hasMore = page.length == _pageSize;
      _loading = false;
    });
  }

  Future<void> _onQueryChanged(String value) async {
    setState(() => _query = value);
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() => _searchResults = null);
      return;
    }
    final results = await ref
        .read(hadithRepositoryProvider)
        .searchInCollection(widget.collectionId, trimmed);
    if (!mounted || _query.trim() != trimmed) return;
    setState(() => _searchResults = results);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final collectionAsync = ref.watch(
      hadithCollectionProvider(widget.collectionId),
    );
    final collection = collectionAsync.value;
    final showingSearch = _searchResults != null;
    final items = showingSearch ? _searchResults! : _items;

    return Scaffold(
      appBar: AppBar(title: Text(collection?.name ?? l10n.navHadith)),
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
              decoration: InputDecoration(
                hintText: l10n.searchInCollectionHint,
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: AppRadii.cardBorderRadius,
                ),
              ),
              onChanged: _onQueryChanged,
            ),
          ),
          if (collection != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  [
                    if (collection.originalName != null)
                      collection.originalName!,
                    l10n.narrationsCountLabel(collection.narrationCount),
                    '${l10n.numberingSchemeLabel}: Open-Hadith-Data',
                  ].join(' · '),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: 0.66),
                  ),
                ),
              ),
            ),
          Expanded(
            child: items.isEmpty && !showingSearch && _loading
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                ? EmptyState(
                    icon: Icons.search_off,
                    title: l10n.search,
                    message: showingSearch
                        ? l10n.noResultsFound
                        : l10n.noActivityYet,
                  )
                : ListView.builder(
                    itemCount:
                        items.length + (!showingSearch && _hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= items.length) {
                        return Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: FilledButton(
                            onPressed: _loading ? null : _loadMore,
                            child: _loading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(l10n.loadMore),
                          ),
                        );
                      }
                      final entry = items[index];
                      return ListTile(
                        leading: Chip(
                          label: Text(entry.referenceNumber),
                          visualDensity: VisualDensity.compact,
                        ),
                        title: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            entry.arabicText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            context.push('/hadith/narration/${entry.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
