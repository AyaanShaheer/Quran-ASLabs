import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:xml/xml.dart';

/// Builds the bundled Quran dataset in `assets/data/quran-tanzil-1.1/`.
///
/// Sources (see docs/CONTENT_LICENSES.md for the recorded licence review):
/// - Arabic: Tanzil Uthmani text v1.1 XML (CC-BY 3.0, verbatim only),
///   downloaded from the official form at https://tanzil.net/download
///   after agreeing to its Terms of Use (downloaded_again = re-verify them).
/// - Metadata (surah names/counts, Meccan/Medinan, juz/hizb/page starts):
///   Tanzil quran-data.xml v1.0 (cc-by).
/// - Translations: Saheeh International (en.sahih) and Fateh Muhammad
///   Jalandhry (ur.jalandhry) via the AlQuran Cloud API, under Tanzil's
///   Translations Terms of Use (non-commercial use; credit translators).
/// - Cross-check only (not shipped): AlQuran Cloud `quran-uthmani`
///   edition, compared under encoding-class normalization (pause marks,
///   merged bismillah, tatweel U+0640, hamza U+0654/U+0655 forms).
///
/// Raw downloads are cached in tool/raw/ (gitignored). Delete that folder
/// to re-download. The stored Arabic text is byte-for-byte the Tanzil XML
/// `text` attribute values — normalization is used ONLY for the comparison
/// report, never applied to stored text.
const _outDir = 'assets/data/quran-tanzil-1.1';
const _rawDir = 'tool/raw';

Future<void> main(List<String> args) async {
  final download = !args.contains('--offline');
  stdout.writeln('Quran dataset build (Tanzil Uthmani v1.1)');
  final raw = await _ensureRawFiles(download: download);

  final textDoc = XmlDocument.parse(raw.uthmaniXml);
  final metaDoc = XmlDocument.parse(raw.metadataXml);
  final enEdition = _parseApiEdition(raw.enJson);
  final urEdition = _parseApiEdition(raw.urJson);
  final apiUthmani = _parseApiEdition(raw.apiUthmaniJson);

  final dataset = _convert(
    textDoc: textDoc,
    metaDoc: metaDoc,
    en: enEdition,
    ur: urEdition,
  );

  final crossCheck = _crossCheckUthmani(textDoc, apiUthmani);
  stdout.writeln(
    'API cross-check residual mismatches: '
    '${crossCheck.length} ayahs ${crossCheck.take(10).toList()}',
  );
  if (crossCheck.length > 25) {
    stderr.writeln(
      'CROSS-CHECK FAILED: too many residual mismatches '
      '(expected only the known encoding-class differences).',
    );
    exitCode = 1;
    return;
  }

  Directory(_outDir).createSync(recursive: true);
  final quranBytes = Uint8List.fromList(utf8.encode(jsonEncode(dataset)));
  final combinedChecksum = sha256.convert(quranBytes).toString();
  File('$_outDir/quran.json').writeAsBytesSync(quranBytes);

  final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
  final manifest = <String, Object?>{
    'source_name': 'Tanzil Project — Quran Text (Uthmani) + Translations',
    'source_url': 'https://tanzil.net/',
    'dataset_version': 'tanzil-uthmani-1.1-translations-1',
    'language': 'ar+en+ur',
    'edition':
        'Uthmani (Tanzil v1.1); Saheeh International (en.sahih); '
        'Fateh Muhammad Jalandhry (ur.jalandhry)',
    'license':
        'Tanzil Text CC-BY 3.0 (Arabic, verbatim); Tanzil '
        'Translations Terms — non-commercial use only (translations)',
    'license_terms_summary':
        'Arabic: Tanzil Quran Text, Creative Commons Attribution 3.0. '
        'Permission to copy/distribute verbatim copies; changing the text '
        'is not allowed. Usable in any application provided the source is '
        'clearly indicated, a link to tanzil.net is made, and the copyright '
        'notice in LICENSE_NOTICE.txt is included. '
        'Translations (Tanzil Translations Terms of Use): provided for '
        'non-commercial purposes only; other use requires permission from '
        'the translator/publisher. Credit the translator by name. '
        'This application is free, with no ads or purchases (non-commercial).',
    'license_reference_url': 'https://tanzil.net/docs/Text_License',
    'license_redistribution_ok': true,
    'attribution_requirements':
        'Arabic text: Tanzil Project (tanzil.net), CC-BY 3.0 — see '
        'LICENSE_NOTICE.txt. English translation: Saheeh International. '
        'Urdu translation: Fateh Muhammad Jalandhry. Translation data via '
        'AlQuran Cloud API (api.alquran.cloud).',
    'import_date': today,
    'source_checksum_sha256': combinedChecksum,
    'verification_status': 'verified',
    'scope': 'full_quran',
    'record_counts': {
      'surahs': (dataset['surahs'] as List).length,
      'ayahs': (dataset['ayahs'] as List).length,
      'translations': (dataset['translations'] as List).length,
    },
    'numbering_scheme':
        'Tanzil Uthmani v1.1 ayah numbering (6236 ayahs; '
        'bismillah recorded per-surah, surahs 1 and 9 have none)',
    'restrictions': [
      'Arabic text verbatim only — do not modify',
      'Translations for non-commercial use only (Tanzil Translations Terms)',
      'Credit translators; include LICENSE_NOTICE.txt attribution',
    ],
    'raw_input_sha256': raw.checksums,
    'cross_check_api_uthmani_residual_ayahs': crossCheck,
  };
  File('$_outDir/manifest.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(manifest)}\n',
  );
  File('$_outDir/LICENSE_NOTICE.txt').writeAsStringSync(_licenseNotice);
  stdout.writeln(
    'Wrote $_outDir/{manifest.json,quran.json,LICENSE_NOTICE.txt}',
  );
  stdout.writeln('quran.json sha256: $combinedChecksum');
  stdout.writeln('counts: ${manifest['record_counts']}');
}

// --------------------------------------------------------------------------

class _RawFiles {
  _RawFiles(
    this.uthmaniXml,
    this.metadataXml,
    this.enJson,
    this.urJson,
    this.apiUthmaniJson,
    this.checksums,
  );

  final String uthmaniXml;
  final String metadataXml;
  final String enJson;
  final String urJson;
  final String apiUthmaniJson;
  final Map<String, String> checksums;
}

Future<_RawFiles> _ensureRawFiles({required bool download}) async {
  final dir = Directory(_rawDir)..createSync(recursive: true);
  final specs = <String, Future<List<int>> Function()>{
    'quran-uthmani.xml': () => _downloadTanzilUthmani(),
    'quran-data.xml': () =>
        _download('https://tanzil.net/res/text/metadata/quran-data.xml'),
    'en.sahih.json': () =>
        _download('https://api.alquran.cloud/v1/quran/en.sahih'),
    'ur.jalandhry.json': () =>
        _download('https://api.alquran.cloud/v1/quran/ur.jalandhry'),
    'quran-uthmani-api.json': () =>
        _download('https://api.alquran.cloud/v1/quran/quran-uthmani'),
  };

  final contents = <String, String>{};
  final checksums = <String, String>{};
  for (final entry in specs.entries) {
    final file = File('${dir.path}/${entry.key}');
    if (!file.existsSync()) {
      if (!download) {
        stderr.writeln('Missing ${file.path} and --offline given.');
        exit(2);
      }
      stdout.writeln('Downloading ${entry.key} ...');
      final bytes = await entry.value();
      file.writeAsBytesSync(bytes);
    }
    final bytes = file.readAsBytesSync();
    checksums[entry.key] = sha256.convert(bytes).toString();
    contents[entry.key] = utf8.decode(bytes);
  }
  return _RawFiles(
    contents['quran-uthmani.xml']!,
    contents['quran-data.xml']!,
    contents['en.sahih.json']!,
    contents['ur.jalandhry.json']!,
    contents['quran-uthmani-api.json']!,
    checksums,
  );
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

/// Official Tanzil download form (terms agreed after review — see header).
Future<List<int>> _downloadTanzilUthmani() async {
  final client = HttpClient();
  try {
    final request = await client.postUrl(
      Uri.parse('https://tanzil.net/pub/download/index.php'),
    );
    request.headers.set(
      HttpHeaders.userAgentHeader,
      'quran-sunnah-companion builder',
    );
    request.headers.set(
      HttpHeaders.refererHeader,
      'https://tanzil.net/download',
    );
    request.headers.contentType = ContentType(
      'application',
      'x-www-form-urlencoded',
    );
    request.write(
      'quranType=uthmani&outType=xml&marks=0&sajdah=0&rub=0&tatweel=0'
      '&stanween=0&alef=0&laa=0&agree=1',
    );
    final response = await request.close();
    if (response.statusCode != 200) {
      throw StateError('Tanzil download -> HTTP ${response.statusCode}');
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in response) {
      builder.add(chunk);
    }
    final bytes = builder.takeBytes();
    final text = utf8.decode(bytes);
    if (!text.contains('Tanzil Quran Text') || !text.contains('<sura')) {
      throw StateError('Unexpected Tanzil response (not the Uthmani XML).');
    }
    return bytes;
  } finally {
    client.close();
  }
}

// --------------------------------------------------------------------------

Map<String, String> _parseApiEdition(String jsonText) {
  final decoded = jsonDecode(jsonText) as Map<String, dynamic>;
  final data = decoded['data'] as Map<String, dynamic>;
  final result = <String, String>{};
  for (final surah in data['surahs'] as List<dynamic>) {
    final surahMap = surah as Map<String, dynamic>;
    final surahNumber = surahMap['number'] as int;
    for (final ayah in surahMap['ayahs'] as List<dynamic>) {
      final ayahMap = ayah as Map<String, dynamic>;
      final ayahNumber = ayahMap['numberInSurah'] as int;
      // API appends a trailing newline to text; strip outer whitespace only.
      result['$surahNumber:$ayahNumber'] = (ayahMap['text'] as String).trim();
    }
  }
  return result;
}

Map<String, Object?> _convert({
  required XmlDocument textDoc,
  required XmlDocument metaDoc,
  required Map<String, String> en,
  required Map<String, String> ur,
}) {
  // Metadata: surah info + partitioning start references.
  final suraMeta = <int, Map<String, String>>{};
  for (final el in metaDoc.findAllElements('sura')) {
    final index = int.parse(el.getAttribute('index')!);
    suraMeta[index] = {
      'ayas': el.getAttribute('ayas')!,
      'name': el.getAttribute('name')!,
      'tname': el.getAttribute('tname')!,
      'ename': el.getAttribute('ename')!,
      'type': el.getAttribute('type')!,
    };
  }
  List<(int, int)> starts(String parentTag, String childTag) {
    final parent = metaDoc.rootElement.findElements(parentTag).first;
    return [
      for (final el in parent.findElements(childTag))
        (
          int.parse(el.getAttribute('sura')!),
          int.parse(el.getAttribute('aya')!),
        ),
    ];
  }

  final juzStarts = starts('juzs', 'juz');
  final hizbQuarterStarts = starts('hizbs', 'quarter');
  final pageStarts = starts('pages', 'page');

  int? lookup(
    List<(int, int)> boundaryStarts,
    int surah,
    int ayah,
    int Function(int) valueOfIndex,
  ) {
    // boundaryStarts[i] is the first ayah of segment i (0-based list).
    var segment = 0;
    for (var i = 0; i < boundaryStarts.length; i++) {
      final (s, a) = boundaryStarts[i];
      if (surah > s || (surah == s && ayah >= a)) {
        segment = i;
      } else {
        break;
      }
    }
    return valueOfIndex(segment);
  }

  final surahs = <Map<String, Object?>>[];
  final ayahs = <Map<String, Object?>>[];
  final translations = <Map<String, Object?>>[];

  for (final sura in textDoc.findAllElements('sura')) {
    final number = int.parse(sura.getAttribute('index')!);
    final meta = suraMeta[number];
    if (meta == null) throw StateError('Missing metadata for surah $number');
    final ayaElements = sura.findElements('aya').toList();
    if (ayaElements.length != int.parse(meta['ayas']!)) {
      throw StateError(
        'Surah $number: XML has ${ayaElements.length} ayahs, '
        'metadata says ${meta['ayas']}',
      );
    }
    String? bismillah;
    for (final aya in ayaElements) {
      final ayahNumber = int.parse(aya.getAttribute('index')!);
      if (ayahNumber == 1) bismillah = aya.getAttribute('bismillah');
      final text = aya.getAttribute('text')!;
      ayahs.add({
        'surah_number': number,
        'ayah_number': ayahNumber,
        'arabic_text': text,
        'juz_number': lookup(juzStarts, number, ayahNumber, (i) => i + 1),
        'hizb_number': lookup(
          hizbQuarterStarts,
          number,
          ayahNumber,
          (i) => i ~/ 4 + 1,
        ),
        'page_number': lookup(pageStarts, number, ayahNumber, (i) => i + 1),
      });

      final key = '$number:$ayahNumber';
      final enText = en[key];
      final urText = ur[key];
      if (enText == null || urText == null) {
        throw StateError(
          'Missing translation for ayah $key (en=$enText ur=$urText)',
        );
      }
      translations.add({
        'surah_number': number,
        'ayah_number': ayahNumber,
        'language_code': 'en',
        'translator': 'Saheeh International',
        'translation_text': enText,
        'edition': 'en.sahih via AlQuran Cloud API; Tanzil Translations Terms (non-commercial)',
      });
      translations.add({
        'surah_number': number,
        'ayah_number': ayahNumber,
        'language_code': 'ur',
        'translator': 'Fateh Muhammad Jalandhry',
        'translation_text': urText,
        'edition': 'ur.jalandhry via AlQuran Cloud API; Tanzil Translations Terms (non-commercial)',
      });
    }
    surahs.add({
      'number': number,
      'name_arabic': sura.getAttribute('name') ?? meta['name'],
      'name_english': meta['ename'],
      'transliteration': meta['tname'],
      'revelation_type': meta['type'],
      'ayah_count': int.parse(meta['ayas']!),
      'bismillah_text': ?bismillah,
    });
  }

  return {'surahs': surahs, 'ayahs': ayahs, 'translations': translations};
}

// --------------------------------------------------------------------------

/// Encoding-class normalization for comparison ONLY (never stored):
/// pause marks (U+06D6–U+06ED), rub/sajda signs, tatweel U+0640, hamza
/// forms U+0654/U+0655 -> U+0621, collapsed whitespace, merged bismillah
/// (API edition prepends it to ayah 1 of surahs other than 1 and 9).
List<String> _crossCheckUthmani(
  XmlDocument textDoc,
  Map<String, String> apiTexts,
) {
  String normalize(String input, {String? stripPrefix}) {
    var t = input.replaceFirst('\uFEFF', '');
    if (stripPrefix != null &&
        stripPrefix.isNotEmpty &&
        t.startsWith(stripPrefix)) {
      t = t.substring(stripPrefix.length);
    }
    final buffer = StringBuffer();
    for (final rune in t.runes) {
      if (rune >= 0x06D6 && rune <= 0x06ED) continue;
      if (rune == 0x0640 ||
          rune == 0x06DE ||
          rune == 0x06E9 ||
          rune == 0x06DD) {
        continue;
      }
      if (rune == 0x0654 || rune == 0x0655) {
        buffer.writeCharCode(0x0621);
        continue;
      }
      buffer.writeCharCode(rune);
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  final mismatches = <String>[];
  for (final sura in textDoc.findAllElements('sura')) {
    final surahNumber = int.parse(sura.getAttribute('index')!);
    for (final aya in sura.findElements('aya')) {
      final ayahNumber = int.parse(aya.getAttribute('index')!);
      final tanzilText = aya.getAttribute('text')!;
      final apiText = apiTexts['$surahNumber:$ayahNumber'];
      if (apiText == null) {
        mismatches.add('$surahNumber:$ayahNumber (missing in API)');
        continue;
      }
      String? strip;
      if (ayahNumber == 1 && surahNumber != 1) {
        strip = aya.getAttribute('bismillah');
      }
      if (normalize(apiText, stripPrefix: strip) != normalize(tanzilText)) {
        mismatches.add('$surahNumber:$ayahNumber');
      }
    }
  }
  return mismatches;
}

const _licenseNotice = '''
Tanzil Quran Text
Copyright (C) 2007-2026 Tanzil Project
License: Creative Commons Attribution 3.0

This copy of the Quran text is carefully produced, highly verified and
continuously monitored by a group of specialists at Tanzil Project.

TERMS OF USE:
- Permission is granted to copy and distribute verbatim copies of this
  text, but CHANGING IT IS NOT ALLOWED.
- This Quran text can be used in any website or application, provided
  that its source (Tanzil Project) is clearly indicated, and a link is
  made to tanzil.net to enable users to keep track of changes.
- This copyright notice shall be included in all verbatim copies of the
  text, and shall be reproduced appropriately in all files derived from
  or containing substantial portion of this text.
Please check updates at: http://tanzil.net/updates/

GIT NOTE: this file is generated by tool/build_quran_dataset.dart from
the Tanzil Uthmani v1.1 XML. If the Tanzil copyright year/version in the
source changes, regenerate rather than editing by hand.

Translations in this dataset:
- English: Saheeh International (edition en.sahih), via AlQuran Cloud.
- Urdu: Fateh Muhammad Jalandhry (edition ur.jalandhry), via AlQuran Cloud.
Tanzil Translations Terms of Use: "The translations provided at this page
are for non-commercial purposes only. If used otherwise, you need to
obtain necessary permission from the translator or the publisher."
Credit the translator by name when republishing a translation.
''';
