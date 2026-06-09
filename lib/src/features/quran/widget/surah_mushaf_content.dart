import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qcf_quran/qcf_quran.dart';

import '../../../core/util/bloc/quran/quran_bloc.dart';
import '../bloc/selected_surah/selected_surah_bloc.dart';
import '../utils/mushaf_page_helpers.dart';
import 'mushaf_reader_content.dart';

class SurahMushafContent extends StatelessWidget {
  const SurahMushafContent({
    this.initialAyatId,
    required this.onLastAyatChanged,
  });

  final int? initialAyatId;
  final ValueChanged<int> onLastAyatChanged;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectedSurahBloc, SelectedSurahState>(
      builder: (context, surahState) {
        final surah = surahState.surah;
        final qurans = context.read<QuranBloc>().state.qurans;

        final startPage = surahStartPage(surah.id);
        final endPage = surahEndPage(surah.id);
        final initialPage = initialAyatId != null
            ? clampPage(
                pageForAyat(qurans, initialAyatId!),
                startPage,
                endPage,
              )
            : startPage;

        return MushafReaderContent(
          key: ValueKey('surah-mushaf-${surah.id}-$initialAyatId'),
          startPage: startPage,
          endPage: endPage,
          initialPage: initialPage,
          title: '${surah.id}. ${surah.nameEn}',
          subtitle: getSurahNameArabic(surah.id),
          onLastAyatChanged: onLastAyatChanged,
        );
      },
    );
  }
}
