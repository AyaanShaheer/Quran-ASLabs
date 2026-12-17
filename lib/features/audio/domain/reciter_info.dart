/// One reciter edition on the Islamic Network CDN.
///
/// [identifier] is the AlQuran Cloud audio edition id (e.g. `ar.alafasy`);
/// [bitrate] is one of the bitrates the CDN publishes for that edition.
/// Copyright in each recitation remains with the reciter/estate — see
/// docs/CONTENT_LICENSES.md L-04 for the recorded streaming terms.
class ReciterInfo {
  const ReciterInfo({
    required this.identifier,
    required this.englishName,
    required this.nativeName,
    required this.bitrate,
  });

  final String identifier;
  final String englishName;
  final String nativeName;
  final int bitrate;

  /// CDN by-ayah audio URL for a global ayah number (1..6236).
  Uri ayahAudioUri(int globalAyahNumber) => Uri.parse(
    'https://cdn.islamic.network/quran/audio/$bitrate/$identifier/$globalAyahNumber.mp3',
  );
}
