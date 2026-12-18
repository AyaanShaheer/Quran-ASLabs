import 'package:material_ui/material_ui.dart';

import '../../../app/localization/app_localizations.dart';
import '../domain/dua_entry.dart';

/// Localized category names + icons for dua groupings.
String duaCategoryLabel(AppLocalizations l10n, DuaCategory category) =>
    switch (category) {
      DuaCategory.marriage => l10n.duaCatMarriage,
      DuaCategory.success => l10n.duaCatSuccess,
      DuaCategory.sleep => l10n.duaCatSleep,
      DuaCategory.forgiveness => l10n.duaCatForgiveness,
      DuaCategory.provision => l10n.duaCatProvision,
      DuaCategory.peace => l10n.duaCatPeace,
      DuaCategory.guidance => l10n.duaCatGuidance,
      DuaCategory.parents => l10n.duaCatParents,
    };

IconData duaCategoryIcon(DuaCategory category) => switch (category) {
  DuaCategory.marriage => Icons.favorite,
  DuaCategory.success => Icons.emoji_events_outlined,
  DuaCategory.sleep => Icons.bedtime_outlined,
  DuaCategory.forgiveness => Icons.favorite_border,
  DuaCategory.provision => Icons.restaurant_outlined,
  DuaCategory.peace => Icons.self_improvement,
  DuaCategory.guidance => Icons.lightbulb_outline,
  DuaCategory.parents => Icons.family_restroom,
};
