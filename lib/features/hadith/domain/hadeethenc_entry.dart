/// One HadeethEnc selected narration, stored verbatim from the source
/// files (en/ar/ur). Translation/explanation strings are null when the
/// source has no version in that language for this entry.
class HadeethEncEntry {
  const HadeethEncEntry({
    required this.hadeethEncId,
    required this.titleAr,
    required this.matnAr,
    this.titleEn,
    this.titleUr,
    this.matnEn,
    this.matnUr,
    this.explanationAr,
    this.explanationEn,
    this.explanationUr,
    this.benefitsAr,
    this.benefitsEn,
    this.benefitsUr,
    this.gradeAr,
    this.gradeEn,
    this.gradeUr,
    this.takhrijAr,
    this.takhrijEn,
    this.takhrijUr,
    this.link,
    this.rowId,
  });

  final int hadeethEncId;
  final String titleAr;
  final String? titleEn;
  final String? titleUr;
  final String matnAr;
  final String? matnEn;
  final String? matnUr;
  final String? explanationAr;
  final String? explanationEn;
  final String? explanationUr;
  final String? benefitsAr;
  final String? benefitsEn;
  final String? benefitsUr;
  final String? gradeAr;
  final String? gradeEn;
  final String? gradeUr;
  final String? takhrijAr;
  final String? takhrijEn;
  final String? takhrijUr;
  final String? link;

  /// Local database row id (null for entries parsed from files/tests).
  final int? rowId;

  String? titleFor(String languageCode) =>
      languageCode == 'ur' ? (titleUr ?? titleEn) : (titleEn ?? titleUr);

  String? matnFor(String languageCode) =>
      languageCode == 'ur' ? (matnUr ?? matnEn) : (matnEn ?? matnUr);

  String? explanationFor(String languageCode) => languageCode == 'ur'
      ? (explanationUr ?? explanationEn ?? explanationAr)
      : (explanationEn ?? explanationAr);

  String? benefitsFor(String languageCode) => languageCode == 'ur'
      ? (benefitsUr ?? benefitsEn ?? benefitsAr)
      : (benefitsEn ?? benefitsAr);

  String? gradeFor(String languageCode) =>
      languageCode == 'ur' ? (gradeUr ?? gradeEn) : (gradeEn ?? gradeUr);

  String? takhrijFor(String languageCode) => languageCode == 'ur'
      ? (takhrijUr ?? takhrijEn ?? takhrijAr)
      : (takhrijEn ?? takhrijAr);

  Map<String, Object?> toJson() => {
    'id': hadeethEncId,
    'title_ar': titleAr,
    if (titleEn != null) 'title_en': titleEn,
    if (titleUr != null) 'title_ur': titleUr,
    'matn_ar': matnAr,
    if (matnEn != null) 'matn_en': matnEn,
    if (matnUr != null) 'matn_ur': matnUr,
    if (explanationAr != null) 'explanation_ar': explanationAr,
    if (explanationEn != null) 'explanation_en': explanationEn,
    if (explanationUr != null) 'explanation_ur': explanationUr,
    if (benefitsAr != null) 'benefits_ar': benefitsAr,
    if (benefitsEn != null) 'benefits_en': benefitsEn,
    if (benefitsUr != null) 'benefits_ur': benefitsUr,
    if (gradeAr != null) 'grade_ar': gradeAr,
    if (gradeEn != null) 'grade_en': gradeEn,
    if (gradeUr != null) 'grade_ur': gradeUr,
    if (takhrijAr != null) 'takhrij_ar': takhrijAr,
    if (takhrijEn != null) 'takhrij_en': takhrijEn,
    if (takhrijUr != null) 'takhrij_ur': takhrijUr,
    if (link != null) 'link': link,
  };

  factory HadeethEncEntry.fromJson(Map<String, dynamic> json) {
    String? opt(String key) {
      final v = json[key];
      if (v == null) return null;
      final s = '$v'.trim();
      return s.isEmpty ? null : s;
    }

    return HadeethEncEntry(
      hadeethEncId: (json['id'] as num).toInt(),
      titleAr: '${json['title_ar'] ?? ''}'.trim(),
      titleEn: opt('title_en'),
      titleUr: opt('title_ur'),
      matnAr: '${json['matn_ar'] ?? ''}'.trim(),
      matnEn: opt('matn_en'),
      matnUr: opt('matn_ur'),
      explanationAr: opt('explanation_ar'),
      explanationEn: opt('explanation_en'),
      explanationUr: opt('explanation_ur'),
      benefitsAr: opt('benefits_ar'),
      benefitsEn: opt('benefits_en'),
      benefitsUr: opt('benefits_ur'),
      gradeAr: opt('grade_ar'),
      gradeEn: opt('grade_en'),
      gradeUr: opt('grade_ur'),
      takhrijAr: opt('takhrij_ar'),
      takhrijEn: opt('takhrij_en'),
      takhrijUr: opt('takhrij_ur'),
      link: opt('link'),
    );
  }
}
