import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/hadeethenc_entry.dart';
import 'hadith_providers.dart';

/// Selected narrations from HadeethEnc (verbatim, credited), paginated
/// with in-corpus search. Titles/snippets follow the UI language.
class HadeethEncListPage extends ConsumerStatefulWidget {
  const HadeethEncListPage({super.key});

  @override
  ConsumerState<HadeethEncListPage> createState() => _HadeethEncListPageState();
}

class _HadeethEncListPageState extends ConsumerState<HadeethEncListPage> {
  static const _pageSize = 30;

  final List<HadeethEncEntry> _items = [];
  bool _loading = false;
  bool _hasMore = true;
  String _query = '';
  List<HadeethEncEntry>? _searchResults;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMore());
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    final page = await ref
        .read(hadeethEncRepositoryProvider)
        .page(offset: _items.length, limit: _pageSize);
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
        .read(hadeethEncRepositoryProvider)
        .search(trimmed);
    if (!mounted || _query.trim() != trimmed) return;
    setState(() => _searchResults = results);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = ref.watch(appSettingsProvider).localeCode;
    final showingSearch = _searchResults != null;
    final items = showingSearch ? _searchResults! : _items;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.selectedHadithsTitle)),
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
                          label: Text('${entry.hadeethEncId}'),
                          visualDensity: VisualDensity.compact,
                        ),
                        title: Text(
                          entry.titleFor(language) ?? entry.titleAr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            entry.matnAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(
                          '/hadith/selected/${entry.hadeethEncId}',
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
