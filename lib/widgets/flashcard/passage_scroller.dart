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
  int? _previousRevealLines;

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
      selector: (state) => state is FlashcardRun ? (state.revealLines ?? 0) : 0,
      builder: (context, revealLines) {
        // Check if we're already in scrolling territory (content exceeds viewport)
        final alreadyScrollable = _scrollController.hasClients &&
                                  _scrollController.position.maxScrollExtent > 0;

        // Detect if new line is being revealed
        final revealingNewLine = _previousRevealLines != null &&
                                 revealLines > _previousRevealLines! &&
                                 revealLines > 0;

        // Only disable AnimatedSize if we're in scrolling territory AND revealing new line
        final willScroll = alreadyScrollable && revealingNewLine;

        // Auto-scroll when new lines revealed
        if (willScroll) {
          // Start scrolling after first layout frame, during fade-in animation
          Future.delayed(const Duration(milliseconds: 50), () {
            if (_scrollController.hasClients && mounted) {
              // Cancel any ongoing animation before starting new one
              _scrollController.jumpTo(_scrollController.offset);
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          });
        }
        _previousRevealLines = revealLines;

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
                                      _body(account, revealLines, willScroll),
                                    ]))))));
      },
    );
  }

  Directionality _body(CurrentAccount account, int revealLines, bool willScroll) {
    final p = AppTheme.dark.textTheme.bodyLarge
        ?.copyWith(height: 1.5, fontSize: 16.0, fontFamily: account.font);

    final lines = VerseService().lines(
        widget.run.verse,
        referenceIncluded: !widget.run.inverse || !widget.run.quizzing
    );

    final totalLines = lines.length;

    // Determine text to show
    final String textToShow;
    final double? lastLineOpacity;

    if (revealLines == 0) {
      // Show all lines (no quiz mode)
      textToShow = lines.join();
      lastLineOpacity = null;
    } else if (revealLines > totalLines) {
      // All lines revealed
      textToShow = lines.join();
      lastLineOpacity = null;
    } else {
      // Show revealed lines with last one animated
      textToShow = lines.getRange(0, revealLines).join();
      lastLineOpacity = 1.0;  // Last revealed line at full opacity
    }

    return Directionality(
      textDirection: account.languageDirection,
      child: Align(
        alignment: Alignment.topLeft,
        child: AnimatedSize(
          duration: willScroll ? Duration.zero : const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          alignment: Alignment.topLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                key: ValueKey('passage-fade-$revealLines'),
                duration: const Duration(milliseconds: 400),
                tween: Tween<double>(begin: 0.0, end: lastLineOpacity ?? 1.0),
                builder: (context, opacity, child) {
                  return Typogram(
                    text: textToShow,
                    style: p,
                    quoteColor: p?.color?.withValues(alpha: 0.8),
                    textAlign: TextAlign.start,
                    overflow: TextOverflow.clip,
                    lastLineOpacity: lastLineOpacity != null ? opacity : null,
                  );
                },
              ),
              if (revealLines > 0 && revealLines < totalLines)
                Text('...', style: p?.copyWith(height: 0.8)),
            ],
          ),
        ),
      ),
    );
  }
}
