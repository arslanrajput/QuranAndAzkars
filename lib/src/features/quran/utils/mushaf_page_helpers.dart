import 'package:qcf_quran/qcf_quran.dart';

import '../../../core/util/model/quran.dart';

int surahStartPage(int surahId) => getPageNumber(surahId, 1);

int surahEndPage(int surahId) =>
    getPageNumber(surahId, getVerseCount(surahId));

int juzStartPage(Qurans qurans, int juzId) {
  final items = qurans.getQuransByJuz(juzId)
    ..sort((a, b) => a.ayatId.compareTo(b.ayatId));
  if (items.isEmpty) return 1;
  return getPageNumber(items.first.surahId, items.first.ayatNumber);
}

int juzEndPage(Qurans qurans, int juzId) {
  final items = qurans.getQuransByJuz(juzId)
    ..sort((a, b) => a.ayatId.compareTo(b.ayatId));
  if (items.isEmpty) return totalPagesCount;
  return getPageNumber(items.last.surahId, items.last.ayatNumber);
}

int? ayatIdForPage(Qurans qurans, int pageNumber) {
  final ranges = getPageData(pageNumber);
  if (ranges.isEmpty) return null;

  final first = ranges.first;
  final surah = int.parse(first['surah'].toString());
  final verse = int.parse(first['start'].toString());

  final matches =
      qurans.getQuransBySurah(surah).where((q) => q.ayatNumber == verse);
  if (matches.isEmpty) return null;
  return matches.first.ayatId;
}

int pageForAyat(Qurans qurans, int ayatId) {
  final quran = qurans.findByAyatId(ayatId);
  if (quran == null) return 1;
  return getPageNumber(quran.surahId, quran.ayatNumber);
}

int clampPage(int page, int startPage, int endPage) {
  if (page < startPage) return startPage;
  if (page > endPage) return endPage;
  return page;
}
