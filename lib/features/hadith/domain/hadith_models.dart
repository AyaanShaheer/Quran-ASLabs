/// Domain views over the local Hadith tables (Milestone 4: Arabic-only
/// Open-Hadith-Data collections; translations/gradings join when a lawful
/// source for them is verified).
class HadithCollectionSummary {
  const HadithCollectionSummary({
    required this.id,
    required this.name,
    required this.narrationCount,
    this.originalName,
    this.edition,
  });

  final int id;
  final String name;
  final String? originalName;
  final String? edition;
  final int narrationCount;
}

class HadithNarrationEntry {
  const HadithNarrationEntry({
    required this.id,
    required this.collectionId,
    required this.collectionName,
    required this.referenceNumber,
    required this.numberingScheme,
    required this.arabicText,
    this.edition,
    this.translationsByLanguage = const {},
    this.translatorsByLanguage = const {},
  });

  final int id;
  final int collectionId;
  final String collectionName;
  final String referenceNumber;
  final String numberingScheme;
  final String arabicText;
  final String? edition;
  final Map<String, String> translationsByLanguage;
  final Map<String, String> translatorsByLanguage;

  String get reference => '$collectionName $referenceNumber';

  String? translationFor(String languageCode) =>
      translationsByLanguage[languageCode];
}

/// One scholar's grading, kept separate from every other assessment.
class HadithGradingEntry {
  const HadithGradingEntry({
    required this.grading,
    required this.scholar,
    required this.gradingSource,
    this.edition,
    this.notes,
  });

  final String grading;
  final String scholar;
  final String gradingSource;
  final String? edition;
  final String? notes;
}

class HadithNarrationDetail {
  const HadithNarrationDetail({required this.entry, required this.gradings});

  final HadithNarrationEntry entry;
  final List<HadithGradingEntry> gradings;
}
