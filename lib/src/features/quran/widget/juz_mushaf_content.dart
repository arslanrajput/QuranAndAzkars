import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/util/bloc/quran/quran_bloc.dart';
import '../bloc/selected_juz/selected_juz_bloc.dart';
import '../utils/mushaf_page_helpers.dart';
import 'mushaf_reader_content.dart';

class JuzMushafContent extends StatelessWidget {
  const JuzMushafContent({
    this.initialAyatId,
    required this.onLastAyatChanged,
  });

  final int? initialAyatId;
  final ValueChanged<int> onLastAyatChanged;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectedJuzBloc, SelectedJuzState>(
      builder: (context, juzState) {
        final juz = juzState.juz;
        final qurans = context.read<QuranBloc>().state.qurans;

        final startPage = juzStartPage(qurans, juz.id);
        final endPage = juzEndPage(qurans, juz.id);
        final initialPage = initialAyatId != null
            ? clampPage(
                pageForAyat(qurans, initialAyatId!),
                startPage,
                endPage,
              )
            : startPage;

        return MushafReaderContent(
          key: ValueKey('juz-mushaf-${juz.id}-$initialAyatId'),
          startPage: startPage,
          endPage: endPage,
          initialPage: initialPage,
          title: juz.englishName,
          subtitle: juz.arabicName,
          onLastAyatChanged: onLastAyatChanged,
        );
      },
    );
  }
}
