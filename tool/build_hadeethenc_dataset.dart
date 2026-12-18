import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:csv/csv.dart';

import 'package:quran_sunnah_companion/features/hadith/domain/hadeethenc_entry.dart';

/// Builds `assets/data/hadeethenc-v1/` from the official HadeethEnc
/// downloads (https://hadeethenc.com/en/browse/download/{en,ur,ar}/csv).
///
/// Licence: HadeethEnc Terms and Policies — contents may be downloaded and
/// republished with: no modification/addition/deletion, clear credit to
/// HadeethEnc.com, version number mentioned and version information kept
/// inside the document, source notified of notes, updates followed, and
/// no inappropriate advertisements. This app is free with no ads, stores
/// the texts verbatim (outer whitespace trim only), credits HadeethEnc
/// on every rendering screen, and records per-language versions in the
/// manifest + LICENSE_NOTICE.txt.
///
/// Join: EN file is the spine (has ar+en fields); UR fields joined by id
/// (subset); AR file used only to cross-check Arabic matn equality.
const _outDir = 'assets/data/hadeethenc-v1';
const _rawDir = 'tool/raw';

Future<void> main(List<String> args) async {
  final download = !args.contains('--offline');
  Directory(_rawDir).createSync(recursive: true);
  Directory(_outDir).createSync(recursive: true);

  final checksums = <String, String>{};
  final en = await _loadLanguage(
    'en',
    download: download,
    checksums: checksums,
  );
  final ur = await _loadLanguage(
    'ur',
    download: download,
    checksums: checksums,
  );
  final ar = await _loadLanguage(
    'ar',
    download: download,
    checksums: checksums,
  );

  var arMismatches = 0;
  final entries = <HadeethEncEntry>[];
  final ids = en.rows.keys.toList()..sort();
  for (final id in ids) {
    final e = en.rows[id]!;
    final u = ur.rows[id];
    final a = ar.rows[id];
    if (a != null && a['matnAr'] != null && a['matnAr'] != e['matnAr']) {
      arMismatches++;
    }
    entries.add(
      HadeethEncEntry(
        hadeethEncId: id,
        titleAr: e['titleAr'] ?? '',
        titleEn: e['titleEn'],
        titleUr: u?['titleUr'],
        matnAr: e['matnAr'] ?? '',
        matnEn: e['matnEn'],
        matnUr: u?['matnUr'],
        explanationAr: e['explanationAr'],
        explanationEn: e['explanationEn'],
        explanationUr: u?['explanationUr'],
        benefitsAr: e['benefitsAr'],
        benefitsEn: e['benefitsEn'],
        benefitsUr: u?['benefitsUr'],
        gradeAr: e['gradeAr'],
        gradeEn: e['gradeEn'],
        gradeUr: u?['gradeUr'],
        takhrijAr: e['takhrijAr'],
        takhrijEn: e['takhrijEn'],
        takhrijUr: u?['takhrijUr'],
        link: e['link'],
      ),
    );
  }
  stdout.writeln(
    'entries: ${entries.length} '
    '(with UR: ${entries.where((e) => e.matnUr != null).length})',
  );
  stdout.writeln('Arabic matn mismatches vs AR file: $arMismatches');
  if (arMismatches > 10) {
    stderr.writeln('CROSS-CHECK FAILED: too many Arabic mismatches.');
    exit(1);
  }

  final dataset = {
    'entries': [for (final e in entries) e.toJson()],
  };
  final bytes = Uint8List.fromList(utf8.encode(jsonEncode(dataset)));
  final checksum = sha256.convert(bytes).toString();
  File('$_outDir/hadeethenc.json').writeAsBytesSync(bytes);

  final manifest = <String, Object?>{
    'source_name':
        'HadeethEnc.com — Encyclopedia of Translated Prophetic Hadiths',
    'source_url': 'https://hadeethenc.com/en',
    'dataset_version': 'en-${en.version}+ur-${ur.version}',
    'language': 'ar+en+ur',
    'edition':
        'HadeethEnc selected narrations (EN ${en.version}, '
        'UR ${ur.version}, AR cross-check ${ar.version})',
    'license': 'HadeethEnc Terms and Policies (republication with conditions)',
    'license_terms_summary':
        'Contents of the translations can be downloaded and republished '
        'under: (1) no modification, addition, or deletion of the content; '
        '(2) clearly refer to the publisher/source (HadeethEnc.com); '
        '(3) mention the version number when republishing; (4) keep the '
        'translation version information inside the document; '
        '(5) notify the source of any note on the translation; '
        '(6) update translations according to the latest version issued; '
        '(7) no inappropriate advertisements when displaying the content. '
        'This app is free with no advertisements; texts are stored '
        'verbatim (outer trim only) and credited on every screen.',
    'license_reference_url': 'https://hadeethenc.com/en',
    'license_redistribution_ok': true,
    'attribution_requirements':
        'HadeethEnc.com (Association for Serving Islamic Content in '
        'Languages) — EN ${en.version} (${en.lastUpdate}), '
        'UR ${ur.version} (${ur.lastUpdate}). Version information kept '
        'in this manifest and LICENSE_NOTICE.txt.',
    'import_date': DateTime.now().toUtc().toIso8601String().substring(0, 10),
    'source_checksum_sha256': checksum,
    'verification_status': 'verified',
    'scope': 'partial',
    'record_counts': {
      'entries': entries.length,
      'entries_with_ur': entries.where((e) => e.matnUr != null).length,
    },
    'numbering_scheme': 'HadeethEnc entry id (source URL id)',
    'restrictions': [
      'No modification, addition, or deletion of the content',
      'Credit HadeethEnc.com; keep version information in the document',
      'No inappropriate advertisements when displaying',
    ],
    'raw_input_sha256': checksums,
  };
  File('$_outDir/manifest.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(manifest)}\n',
  );
  File('$_outDir/LICENSE_NOTICE.txt')
      .writeAsStringSync(_licenseNotice(en: en, ur: ur));
  stdout.writeln(
    'Wrote $_outDir/{manifest.json,hadeethenc.json,LICENSE_NOTICE.txt}',
  );
  stdout.writeln('hadeethenc.json sha256: $checksum');
}

class _LangFile {
  const _LangFile(this.version, this.lastUpdate, this.rows);
  final String version;
  final String lastUpdate;
  final Map<int, Map<String, String?>> rows;
}

Future<_LangFile> _loadLanguage(
  String lang, {
  required bool download,
  required Map<String, String> checksums,
}) async {
  final path = '$_rawDir/he-$lang.csv';
  final file = File(path);
  if (!file.existsSync()) {
    if (!download) {
      stderr.writeln('Missing $path and --offline given.');
      exit(2);
    }
    stdout.writeln('Downloading HadeethEnc $lang CSV ...');
    final bytes = await _download(
      'https://hadeethenc.com/en/browse/download/$lang/csv',
    );
    file.writeAsBytesSync(bytes);
  }
  checksums['he-$lang.csv'] = sha256.convert(file.readAsBytesSync()).toString();

  String version = 'unknown';
  String lastUpdate = 'unknown';
  Map<String, int>? headerIndex;
  final rows = <int, Map<String, String?>>{};
  await for (final row
      in file
          .openRead()
          .transform(utf8.decoder)
          .transform(const CsvDecoder(fieldDelimiter: ','))) {
    if (row.isEmpty) continue;
    final first = '${row[0]}';
    if (first.startsWith('#')) {
      final v = RegExp(r'\(v([0-9.]+)\)').firstMatch(first);
      if (v != null) version = 'v${v.group(1)}';
      final u = RegExp(r'Last update:\s*([^\n]+)').firstMatch(first);
      if (u != null) lastUpdate = u.group(1)!.trim();
      continue;
    }
    if (headerIndex == null) {
      headerIndex = {for (var i = 0; i < row.length; i++) '${row[i]}': i};
      continue;
    }
    final id = int.tryParse(first.trim());
    if (id == null) continue;
    String? col(String name) {
      final idx = headerIndex![name];
      if (idx == null || idx >= row.length) return null;
      final v = '${row[idx]}'.trim();
      return v.isEmpty ? null : v;
    }

    rows[id] = {
      'titleAr': col('title_ar') ?? col('title'),
      'titleEn': col('title'),
      'titleUr': col('title'),
      'matnAr': col('hadith_text_ar') ?? col('hadith_text'),
      'matnEn': col('hadith_text'),
      'matnUr': col('hadith_text'),
      'explanationAr': col('explanation_ar') ?? col('explanation'),
      'explanationEn': col('explanation'),
      'explanationUr': col('explanation'),
      'benefitsAr': col('benefits_ar') ?? col('benefits'),
      'benefitsEn': col('benefits'),
      'benefitsUr': col('benefits'),
      'gradeAr': col('grade_ar') ?? col('grade'),
      'gradeEn': col('grade'),
      'gradeUr': col('grade'),
      'takhrijAr': col('takhrij_ar'),
      'takhrijEn': col('takhrij'),
      'takhrijUr': col('takhrij'),
      'link': col('link'),
    };
  }
  // The EN/UR files share one schema; the AR file uses different column
  // names (title/hadith_text/...) which the fallbacks above already map.
  // For EN/UR files, hadith_text is the localized matn.
  return _LangFile(version, lastUpdate, rows);
}

Future<List<int>> _download(String url) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse(url));
    request.headers.set(
      HttpHeaders.userAgentHeader,
      'quran-sunnah-companion builder',
    );
    final response = await request.close();
    if (response.statusCode != 200) {
      throw StateError('GET $url -> HTTP ${response.statusCode}');
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response) {
      builder.add(chunk);
    }
    return builder.takeBytes();
  } finally {
    client.close();
  }
}

String _licenseNotice({required _LangFile en, required _LangFile ur}) {
  return '''
#---------------------------
# Translated Prophetic Hadiths (selected narrations dataset)
# Source: https://hadeethenc.com/en
# English version: ${en.version} (last update ${en.lastUpdate})
# Urdu version: ${ur.version} (last update ${ur.lastUpdate})
# PLEASE DON'T REMOVE THIS IMPORTANT INFORMATION!
#---------------------------

Terms and Policies (HadeethEnc.com):
Contents of the translations can be downloaded and republished under:
1. No modification, addition, or deletion of the content.
2. Clearly refer to the publisher and source (HadeethEnc.com).
3. Mention the version number when republishing the translation.
4. Keep the translation version information inside the document.
5. Notify the source (HadeethEnc.com) of any note on the translation.
6. Update translations according to the latest version issued by the source.
7. Do not include inappropriate advertisements when displaying the content.

This dataset stores the published texts verbatim (outer whitespace trim
only), credits HadeethEnc.com on every rendering screen, and keeps the
version information above inside this document, per the terms.
''';
}
