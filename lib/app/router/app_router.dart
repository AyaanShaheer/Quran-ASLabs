import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_shell.dart';
import '../../features/bookmarks/presentation/saved_page.dart';
import '../../features/hadith/presentation/hadeethenc_detail_page.dart';
import '../../features/hadith/presentation/hadeethenc_list_page.dart';
import '../../features/hadith/presentation/hadith_collection_page.dart';
import '../../features/hadith/presentation/hadith_narration_page.dart';
import '../../features/hadith/presentation/hadith_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/quran/presentation/quran_page.dart';
import '../../features/quran/presentation/quran_reader_page.dart';
import '../../features/search/presentation/search_page.dart';
import '../../features/settings/presentation/more_page.dart';

/// App routing: a [StatefulShellRoute] keeps each of the five tabs' state
/// alive; `/search` is pushed full-screen above the shell.
///
/// Branch order is the bottom-navigation order — keep in sync with AppShell:
/// 0 Home, 1 Quran, 2 Hadith, 3 Saved, 4 More.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (context, state) => const HomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/quran',
                builder: (context, state) => const QuranPage(),
                routes: [
                  GoRoute(
                    path: 'surah/:number',
                    builder: (context, state) {
                      final number =
                          int.tryParse(state.pathParameters['number']!) ?? 1;
                      final ayah =
                          int.tryParse(
                            state.uri.queryParameters['ayah'] ?? '',
                          ) ??
                          1;
                      return QuranReaderPage(
                        surahNumber: number,
                        initialAyah: ayah,
                      );
                    },
                  ),
                  GoRoute(
                    path: 'juz/:juz',
                    builder: (context, state) {
                      final juz =
                          int.tryParse(state.pathParameters['juz']!) ?? 1;
                      return QuranReaderPage(juzNumber: juz);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/hadith',
                builder: (context, state) => const HadithPage(),
                routes: [
                  GoRoute(
                    path: 'collection/:id',
                    builder: (context, state) => HadithCollectionPage(
                      collectionId:
                          int.tryParse(state.pathParameters['id']!) ?? 0,
                    ),
                  ),
                  GoRoute(
                    path: 'selected',
                    builder: (context, state) => const HadeethEncListPage(),
                  ),
                  GoRoute(
                    path: 'selected/:id',
                    builder: (context, state) => HadeethEncDetailPage(
                      hadeethEncId:
                          int.tryParse(state.pathParameters['id']!) ?? 0,
                    ),
                  ),
                  GoRoute(
                    path: 'narration/:id',
                    builder: (context, state) => HadithNarrationPage(
                      narrationId:
                          int.tryParse(state.pathParameters['id']!) ?? 0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/saved',
                builder: (context, state) => const SavedPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MorePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/search', builder: (context, state) => const SearchPage()),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: Center(child: Text('No route for ${state.uri}')),
    ),
  );
});
