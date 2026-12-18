import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/presentation/settings_providers.dart';
import 'configuration/app_config.dart';
import 'localization/app_localizations.dart';
import 'router/app_router.dart';
import '../core/widgets/animated_background.dart';
import 'theme/app_theme.dart';

/// Root app widget. Theme mode and UI locale come from persisted settings;
/// routing is a single GoRouter provided by [routerProvider].
class QuranSunnahApp extends ConsumerWidget {
  const QuranSunnahApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: settings.isWarmTheme ? AppTheme.warm() : AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.isWarmTheme ? ThemeMode.light : settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: AnimatedBackground(
              baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
          ?child,
        ],
      ),
    );
  }
}
