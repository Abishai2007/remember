import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/verse_service.dart';

import '../../theme.dart';

class PassageScroller extends StatefulWidget {
  final FlashcardBloc bloc;
  final FlashcardRun run;

  const PassageScroller({super.key, required this.bloc, required this.run});

  @override
  State<StatefulWidget> createState() {
    return _PassageScrollerState();
  }
}

class _PassageScrollerState extends State<PassageScroller> {
  final ScrollController _scrollController =
      ScrollController(initialScrollOffset: 0);

  @override
  void initState() {
    super.initState();
    final lines =
        VerseService().lines(widget.run.verse, referenceIncluded: false);
    if ((widget.run.revealLines > 0 &&
        widget.run.revealLines <= lines.length)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext ctx) {
    final account = I<CurrentAccount>();
    return BlocSelector<FlashcardBloc, FlashcardState, int>(
      bloc: widget.bloc,
      selector: (state) => state is FlashcardRun ? state.revealLines : 0,
      builder: (context, revealLines) {
        return LayoutBuilder(
            builder: (BuildContext context, BoxConstraints viewport) =>
                RawScrollbar(
                    thumbColor: AppTheme.dark.focusColor,
                    thickness: 8,
                    radius: const Radius.circular(8),
                    mainAxisMargin: 8,
                    controller: _scrollController,
                    thumbVisibility: true,
                    child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context)
                            .copyWith(scrollbars: false),
                        child: SingleChildScrollView(
                            key: const PageStorageKey<String>('passage_scroller'),
                            controller: _scrollController,
                            child: Container(
                                padding: const EdgeInsets.all(16.0),
                                constraints: BoxConstraints(
                                  minHeight: viewport.maxHeight,
                                  minWidth: double.infinity,
                                ),
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      _body(account, revealLines),
                                    ]))))));
      },
    );
  }

  Directionality _body(CurrentAccount account, int revealLines) {
    final p = AppTheme.dark.textTheme.bodyLarge
        ?.copyWith(height: 1.5, fontSize: 16.0, fontFamily: account.font);

    final lines = VerseService().lines(
        widget.run.verse,
        referenceIncluded: !widget.run.inverse || !widget.run.quizzing
    );

    final totalLines = lines.length;
    final hasNextLine = revealLines > 0 && revealLines < totalLines;

    return Directionality(
      textDirection: account.languageDirection,
      child: Align(
        alignment: Alignment.topLeft,
        child: AnimatedSize(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          alignment: Alignment.topLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // All lines when revealLines = 0 (initial state)
              if (revealLines == 0)
                Typogram(
                  text: lines.join(),
                  style: p,
                  quoteColor: p?.color?.withValues(alpha: 0.8),
                  textAlign: TextAlign.start,
                  overflow: TextOverflow.clip,
                ),

              // Stable revealed lines (0 to revealLines-2) - joined to maintain spacing
              if (revealLines > 1)
                Typogram(
                  text: lines.getRange(0, revealLines - 1).join(),
                  style: p,
                  quoteColor: p?.color?.withValues(alpha: 0.8),
                  textAlign: TextAlign.start,
                  overflow: TextOverflow.clip,
                ),

              // Most recently revealed line (animates in)
              if (revealLines > 0 && revealLines <= totalLines)
                AnimatedOpacity(
                  key: ValueKey('line-${revealLines - 1}'),
                  opacity: 1.0,
                  duration: const Duration(milliseconds: 400),
                  child: Typogram(
                    text: lines[revealLines - 1],
                    style: p,
                    quoteColor: p?.color?.withValues(alpha: 0.8),
                    textAlign: TextAlign.start,
                    overflow: TextOverflow.clip,
                  ),
                ),

              // Ellipsis (flows naturally after revealed content)
              if (hasNextLine)
                Text('...', style: p),

              // Next line (invisible, pre-positioned for smooth reveal)
              if (hasNextLine)
                AnimatedOpacity(
                  key: ValueKey('line-$revealLines'),
                  opacity: 0.0,
                  duration: const Duration(milliseconds: 400),
                  child: Typogram(
                    text: lines[revealLines],
                    style: p,
                    quoteColor: p?.color?.withValues(alpha: 0.8),
                    textAlign: TextAlign.start,
                    overflow: TextOverflow.clip,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
