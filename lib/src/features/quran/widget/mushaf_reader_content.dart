import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qcf_quran/qcf_quran.dart';

import '../../../core/util/bloc/quran/quran_bloc.dart';
import '../../../core/util/constants.dart';
import '../utils/mushaf_page_helpers.dart';

class MushafReaderContent extends StatefulWidget {
  const MushafReaderContent({
    super.key,
    required this.startPage,
    required this.endPage,
    required this.initialPage,
    required this.title,
    required this.subtitle,
    required this.onLastAyatChanged,
    this.onPageNumberChanged,
  });

  final int startPage;
  final int endPage;
  final int initialPage;
  final String title;
  final String subtitle;
  final ValueChanged<int> onLastAyatChanged;
  final ValueChanged<int>? onPageNumberChanged;

  @override
  State<MushafReaderContent> createState() => _MushafReaderContentState();
}

class _MushafReaderContentState extends State<MushafReaderContent> {
  late final PageController _pageController;
  late int _currentPage;
  int? _lastSavedAyatId;

  @override
  void initState() {
    super.initState();
    _currentPage = clampPage(
      widget.initialPage,
      widget.startPage,
      widget.endPage,
    );
    _pageController = PageController(
      initialPage: _currentPage - widget.startPage,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ayatId =
          ayatIdForPage(context.read<QuranBloc>().state.qurans, _currentPage);
      if (ayatId == null || _lastSavedAyatId == ayatId) return;
      _lastSavedAyatId = ayatId;
      widget.onLastAyatChanged(ayatId);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handlePageChanged(int index) {
    final pageNumber = widget.startPage + index;
    if (_currentPage == pageNumber) return;

    setState(() => _currentPage = pageNumber);
    widget.onPageNumberChanged?.call(pageNumber);

    final qurans = context.read<QuranBloc>().state.qurans;
    final ayatId = ayatIdForPage(qurans, pageNumber);
    if (ayatId == null || _lastSavedAyatId == ayatId) return;

    _lastSavedAyatId = ayatId;
    widget.onLastAyatChanged(ayatId);
  }

  @override
  Widget build(BuildContext context) {
    final pageCount = widget.endPage - widget.startPage + 1;
    final theme = QcfThemeData(
      pageBackgroundColor: Colors.white,
      verseTextColor: const Color(0xFF1A1A1A),
      showHeader: true,
      showBasmala: true,
    );

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
            child: Column(
              children: [
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: kDarkTextColor,
                      ),
                ),
                SizedBox(height: 2.h),
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: kDarkTextColor.withValues(alpha: 0.85),
                        fontFamily: 'Uthman',
                      ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Page $_currentPage',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: kDarkTextColor.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: EdgeInsets.fromLTRB(8.w, 4.h, 8.w, 0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: kBottomSheetBorderRadius,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pageCount,
                  onPageChanged: _handlePageChanged,
                  itemBuilder: (context, index) {
                    final pageNumber = widget.startPage + index;
                    return QcfPage(
                      pageNumber: pageNumber,
                      theme: theme,
                      sp: 1.sp,
                      h: 1.h,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
