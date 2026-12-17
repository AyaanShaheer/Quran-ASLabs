import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:csv/csv.dart';

/// Builds the bundled Hadith dataset in `assets/data/hadith-odbl/`.
///
/// Source: Open-Hadith-Data (github.com/mhashim6/Open-Hadith-Data),
/// database under ODbL 1.0, contents under DbCL 1.0 (see repo LICENSE).
/// Original CSVs derive from hadith-islamware.
///
/// What is taken, per collection (Sahih al-Bukhari, Sahih Muslim):
/// column 1 (diacritised narration text) of the *_mushakkala_mufassala CSVs.
/// What is deliberately NOT taken:
/// - column 3, the tafseel (elaboration/commentary) — excluded entirely;
/// - translations — none included: no redistributable English/Urdu
///   translation of these collections has been verified (Sunnah.com
///   prohibits mass reproduction of its data; the widespread English
///   texts are copyrighted Darussalam/Siddiqi translations);
/// - book/chapter structure — the source provides none; narrations are
///   stored as a flat sequence in the source's own numbering and the UI
///   presents them as such. No structure is fabricated.
///
/// Documented encoding normalization (words/diacritics unchanged): the
/// source wraps narrator names/special words in U+200F marker characters
/// with double spaces (highlight markup). Markers are removed and runs
/// of spaces collapsed to one; the result is cross-checked against the
/// source's plain (undiacritised) CSVs after diacritic stripping.
///
/// Raw downloads are cached in tool/raw/ (gitignored).
const _outDir = 'assets/data/hadith-odbl';
const _rawDir = 'tool/raw';

const _collections = [
  (
    id: 'bukhari',
    name: 'Sahih al-Bukhari',
    originalName: 'صحيح البخاري',
    mushakkalaFile: 'ohd-bukhari-mushakkala.csv',
    plainFile: 'ohd-bukhari-plain.csv',
    mushakkalaUrl: 'https://raw.githubusercontent.com/mhashim6/Open-Hadith-Data/master/Sahih_Al-Bukhari/sahih_al-bukhari_ahadith_mushakkala_mufassala.utf8.csv',
    plainUrl: 'https://raw.githubusercontent.com/mhashim6/Open-Hadith-Data/master/Sahih_Al-Bukhari/sahih_al-bukhari_ahadith.utf8.csv',
  ),
  (
    id: 'muslim',
    name: 'Sahih Muslim',
    originalName: 'صحيح مسلم',
    mushakkalaFile: 'ohd-muslim-mushakkala.csv',
    plainFile: 'ohd-muslim-plain.csv',
    mushakkalaUrl: 'https://raw.githubusercontent.com/mhashim6/Open-Hadith-Data/master/Sahih_Muslim/sahih_muslim_ahadith_mushakkala_mufassala.utf8.csv',
    plainUrl: 'https://raw.githubusercontent.com/mhashim6/Open-Hadith-Data/master/Sahih_Muslim/sahih_muslim_ahadith.utf8.csv',
  ),
];

Future<void> main(List<String> args) async {
  final download = !args.contains('--offline');
  stdout.writeln('Hadith dataset build (Open-Hadith-Data, ODbL)');
  Directory(_rawDir).createSync(recursive: true);
  Directory(_outDir).createSync(recursive: true);

  final checksums = <String, String>{};
  final narrations = <Map<String, Object?>>[];

  for (final collection in _collections) {
    final mushakkalaPath = await _ensureFile(
      collection.mushakkalaFile,
      collection.mushakkalaUrl,
      download: download,
      checksums: checksums,
    );
    final plainPath = await _ensureFile(
      collection.plainFile,
      collection.plainUrl,
      download: download,
      checksums: checksums,
    );

    final plainTexts = await _readPlainTexts(plainPath);
    final converted = await _convertCollection(
      collectionId: collection.id,
      mushakkalaPath: mushakkalaPath,
      plainTexts: plainTexts,
    );
    narrations.addAll(converted);
    stdout.writeln('${collection.id}: ${converted.length} narrations');
  }

  final dataset = <String, Object?>{
    'collections': [
      for (final c in _collections)
        {
          'id': c.id,
          'name': c.name,
          'original_name': c.originalName,
          'edition': 'Open-Hadith-Data mushakkala (diacritised), master',
        },
    ],
    'books': <Object?>[],
    'chapters': <Object?>[],
    'narrations': narrations,
    'translations': <Object?>[],
    'gradings': <Object?>[],
  };

  final hadithBytes = Uint8List.fromList(utf8.encode(jsonEncode(dataset)));
  final checksum = sha256.convert(hadithBytes).toString();
  File('$_outDir/hadith.json').writeAsBytesSync(hadithBytes);

  final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
  final bukhariCount = narrations
      .where((n) => n['collection_id'] == 'bukhari')
      .length;
  final muslimCount = narrations.length - bukhariCount;
  final manifest = <String, Object?>{
    'source_name': 'Open-Hadith-Data (mhashim6)',
    'source_url': 'https://github.com/mhashim6/Open-Hadith-Data',
    'dataset_version': 'ohd-mushakkala-master-2026-12-16',
    'language': 'ar',
    'edition':
        'Diacritised (mushakkala) narration text columns only; '
        'elaboration (tafseel) column excluded; no translations, no gradings',
    'license':
        'Open Database License 1.0 (database) + Database Contents '
        'License 1.0 (contents)',
    'license_terms_summary':
        'The Open-Hadith-Data database is licensed under ODbL 1.0 and its '
        'contents under DbCL 1.0 (see the source repository LICENSE). '
        'Attribution to Open-Hadith-Data contributors is required by the '
        'ODbL. This bundled dataset is a derivative database offered '
        'under ODbL 1.0. Changes from the source files: elaboration '
        'column excluded; U+200F highlight markers and their double '
        'spaces removed (words and diacritics unchanged); restructured '
        'as JSON with explicit numbering-scheme references.',
    'license_reference_url': 'http://opendatacommons.org/licenses/odbl/1.0/',
    'license_redistribution_ok': true,
    'attribution_requirements':
        'Arabic hadith text: Open-Hadith-Data project '
        '(github.com/mhashim6/Open-Hadith-Data) by mhashim6 and '
        'contributors, originally from hadith-islamware. Database © '
        'Open-Hadith-Data contributors, ODbL 1.0; contents DbCL 1.0.',
    'import_date': today,
    'source_checksum_sha256': checksum,
    'verification_status': 'verified',
    'scope': 'partial',
    'record_counts': {
      'collections': 2,
      'books': 0,
      'chapters': 0,
      'narrations': narrations.length,
      'translations': 0,
      'gradings': 0,
    },
    'numbering_scheme':
        'Open-Hadith-Data sequential numbering per '
        'collection (Sahih al-Bukhari 1..$bukhariCount; Sahih Muslim '
        '1..$muslimCount) — not the Abd al-Baqi/Sunnah.com numbering',
    'restrictions': [
      'Attribute Open-Hadith-Data contributors (ODbL)',
      'Offer this derivative database under ODbL 1.0',
      'No translations or gradings are included in this dataset',
    ],
    'raw_input_sha256': checksums,
    'conversion_notes': {
      'marker_normalization':
          'Removed U+200F markers and collapsed multi-space runs in the '
          'diacritised text column; cross-checked against the plain '
          'CSV after diacritic stripping (see build output).',
      'excluded_columns': 'tafseel (elaboration) column 3 excluded',
    },
  };
  File('$_outDir/manifest.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(manifest)}\n',
  );
  File('$_outDir/LICENSE_NOTICE.txt').writeAsStringSync(_licenseNotice);
  stdout.writeln(
    'Wrote $_outDir/{manifest.json,hadith.json,LICENSE_NOTICE.txt}',
  );
  stdout.writeln('hadith.json sha256: $checksum');
}

Future<String> _ensureFile(
  String name,
  String url, {
  required bool download,
  required Map<String, String> checksums,
}) async {
  final file = File('$_rawDir/$name');
  if (!file.existsSync()) {
    if (!download) {
      stderr.writeln('Missing ${file.path} and --offline given.');
      exit(2);
    }
    stdout.writeln('Downloading $name ...');
    final bytes = await _download(url);
    file.writeAsBytesSync(bytes);
  }
  checksums[name] = sha256.convert(file.readAsBytesSync()).toString();
  return file.path;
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

/// Plain (undiacritised) CSV: [number, text] rows used for cross-checking.
Future<Map<String, String>> _readPlainTexts(String path) async {
  final result = <String, String>{};
  await for (final row
      in File(path)
          .openRead()
          .transform(utf8.decoder)
          .transform(const CsvDecoder(fieldDelimiter: ','))) {
    if (row.length < 2) continue;
    result['${row[0]}'] = '${row[1]}';
  }
  return result;
}

String _stripMarkers(String diacritised) {
  final withoutMarkers = diacritised.replaceAll('\u200F', '');
  return withoutMarkers.replaceAll(RegExp(r' {2,}'), ' ').trim();
}

String _stripDiacritics(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    // Arabic vowel marks U+064B..U+0652 and superscript alef U+0670.
    if ((rune >= 0x064B && rune <= 0x0652) || rune == 0x0670) continue;
    buffer.writeCharCode(rune);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

Future<List<Map<String, Object?>>> _convertCollection({
  required String collectionId,
  required String mushakkalaPath,
  required Map<String, String> plainTexts,
}) async {
  final narrations = <Map<String, Object?>>[];
  var mismatches = 0;
  var expected = 1;
  await for (final row
      in File(mushakkalaPath)
          .openRead()
          .transform(utf8.decoder)
          .transform(const CsvDecoder(fieldDelimiter: ','))) {
    if (row.isEmpty || row.length < 2) continue;
    final number = '${row[0]}'.trim();
    if (number != '$expected') {
      throw StateError(
        '$collectionId: expected narration $expected, got "$number" '
        '(source numbering is not sequential — refusing to guess).',
      );
    }
    expected++;
    final cleaned = _stripMarkers('${row[1]}');
    // Cross-check: marker-stripped diacritised text, diacritics removed,
    // must equal the source's plain text for the same number.
    final plain = plainTexts[number];
    if (plain == null || _stripDiacritics(cleaned) != _stripDiacritics(plain)) {
      mismatches++;
      if (mismatches <= 3) {
        stderr.writeln('cross-check mismatch at $collectionId:$number');
      }
    }
    narrations.add({
      'id': '$collectionId-$number',
      'collection_id': collectionId,
      'book_id': '',
      'reference_number': number,
      'numbering_scheme': 'Open-Hadith-Data sequential numbering',
      'arabic_text': cleaned,
      'edition': 'Open-Hadith-Data mushakkala (diacritised), master',
    });
  }
  stdout.writeln(
    '$collectionId plain-text cross-check mismatches: $mismatches '
    '/ ${narrations.length}',
  );
  if (mismatches > 0) {
    stderr.writeln(
      'CROSS-CHECK FAILED for $collectionId — inspect the '
      'source files before shipping this dataset.',
    );
    exit(1);
  }
  return narrations;
}

const _licenseNotice = '''
Hadith Arabic texts (Sahih al-Bukhari, Sahih Muslim) in this dataset:

Source: Open-Hadith-Data project
  https://github.com/mhashim6/Open-Hadith-Data
  by mhashim6 and contributors
Originally from: hadith-islamware
  https://github.com/ceefour/hadith-islamware

Database: Open Database License (ODbL) 1.0
  http://opendatacommons.org/licenses/odbl/1.0/
Contents: Database Contents License (DbCL) 1.0
  http://opendatacommons.org/licenses/dbcl/1.0/

© Open-Hadith-Data contributors.

This bundled dataset is a derivative database and is offered under
ODbL 1.0. Changes from the source files: the elaboration (tafseel)
column is excluded; U+200F highlight markers and their double spaces
were removed (words and diacritics unchanged); the texts were
restructured as JSON in the source's own sequential numbering
(Sahih al-Bukhari 1..7008, Sahih Muslim 1..5362 at build time) —
this numbering is not the Abd al-Baqi / Sunnah.com numbering.

No translations and no gradings are included in this dataset: no
redistributable translation or grading source has been verified.
''';
