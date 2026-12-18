/// One search result. [reference] is display-ready (e.g. `2:255` or a hadith
/// reference); [arabicText]/[translationText] are unmodified source copies for
/// highlighting/presentation — search never alters displayed source text.
class SearchHit {
  const SearchHit({
    required this.kind,
    required this.reference,
    required this.arabicText,
    required this.translationText,
    required this.languageCode,
    this.surahNumber,
    this.ayahNumber,
    this.narrationId,
    this.ayahId,
    this.hadeethEncId,
  });

  /// 'ayah' | 'hadith' | 'selected' (HadeethEnc selected narration)
  final String kind;
  final String reference;
  final String? arabicText;
  final String? translationText;
  final String? languageCode;
  final int? surahNumber;
  final int? ayahNumber;
  final int? narrationId;
  final int? ayahId;
  final int? hadeethEncId;
}
