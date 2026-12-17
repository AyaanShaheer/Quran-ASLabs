/// Domain views over the local Quran tables. Presentation depends on these,
/// never on Drift row types directly.
class SurahSummary {
  const SurahSummary({
    required this.id,
    required this.number,
    required this.nameArabic,
    required this.ayahCount,
    this.nameEnglish,
    this.transliteration,
    this.revelationType,
    this.bismillahText,
  });

  final int id;
  final int number;
  final String nameArabic;
  final String? nameEnglish;
  final String? transliteration;
  final String? revelationType;
  final int ayahCount;

  /// Surah-specific bismillah from the source edition (null for 1 and 9).
  final String? bismillahText;

  String get displayName => transliteration ?? nameEnglish ?? nameArabic;
}

class AyahEntry {
  const AyahEntry({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.arabicText,
    this.juzNumber,
    this.translationsByLanguage = const {},
    this.translatorsByLanguage = const {},
  });

  final int id;
  final int surahNumber;
  final int ayahNumber;
  final String arabicText;
  final int? juzNumber;
  final Map<String, String> translationsByLanguage;
  final Map<String, String> translatorsByLanguage;

  String get reference => '$surahNumber:$ayahNumber';

  String? translationFor(String languageCode) =>
      translationsByLanguage[languageCode];
}

class SurahDetail {
  const SurahDetail({required this.surah, required this.ayahs});

  final SurahSummary surah;
  final List<AyahEntry> ayahs;
}

class JuzSummary {
  const JuzSummary({
    required this.juz,
    required this.startSurahNumber,
    required this.startAyahNumber,
  });

  final int juz;
  final int startSurahNumber;
  final int startAyahNumber;

  String get startReference => '$startSurahNumber:$startAyahNumber';
}
