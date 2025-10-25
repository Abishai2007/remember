import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/blocs/flashcard/flashcard_bloc.dart';
import 'package:remem_me/blocs/flashcard/flashcard_state.dart';
import 'package:remem_me/services/text_service.dart';

import '../../models/models.dart';
import '../../services/verse_service.dart';
import '../../theme.dart';
import '../audio/audio.dart';
import 'flashcard.dart';
import 'hint_animation_controller.dart';

class FlashcardReference extends FlashcardLayout {
  final GlobalKey<VoiceRecorderState>? voiceRecorderKey;
  final void Function()? onHint;
  final FlashcardBloc bloc;

  const FlashcardReference({
    super.key,
    this.voiceRecorderKey,
    required this.bloc,
    required super.run,
    super.onTap,
    super.onLongPress,
    this.onHint,
  });

  @override
  final gradientBegin = Alignment.topRight;
  @override
  final gradientEnd = Alignment.bottomLeft;

  @override
  Widget content(BuildContext ctx) {
    final account = I<CurrentAccount>();
    final textDirection = account.langRefDirection;
    final hintsEnabled = !run.inverse && !run.reverse;

    // Determine if we're in landscape mode
    final isLandscape = MediaQuery.of(ctx).orientation == Orientation.landscape;

    return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Stack(alignment: AlignmentDirectional.topCenter, children: [
          Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (run.verse.source != null) ...[
                  _source(),
                  const SizedBox(height: 6.0, width: double.infinity),
                ],
                _title(ctx, textDirection),
                const SizedBox(height: 8.0, width: double.infinity),
                BlocSelector<FlashcardBloc, FlashcardState, Set<FlashcardHint>?>(
                  bloc: bloc,
                  selector: (state) =>
                      state is FlashcardRun ? state.hinting : null,
                  builder: (context, hinting) {
                    return _AnimatedHintsContent(
                      hinting: hinting,
                      run: run,
                      textDirection: textDirection,
                      account: account,
                      textShadows: textShadows(),
                    );
                  },
                ),
              ]),
          // Position buttons based on orientation
          if (hintsEnabled)
            isLandscape
                ? Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Center(child: _hintButton(ctx)))
                : Positioned(top: 0, child: _hintButton(ctx)),
          if (voiceRecorderKey != null)
            isLandscape
                ? Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Center(child: VoiceRecorder(key: voiceRecorderKey)))
                : Positioned(
                    bottom: 0, child: VoiceRecorder(key: voiceRecorderKey))
        ]));
  }

  Text _source() {
    return Text(run.verse.source!,
        textAlign: TextAlign.center,
        style: AppTheme.dark.textTheme.titleMedium!
            .copyWith(color: Colors.white70, shadows: textShadows()));
  }

  Text _title(BuildContext ctx, TextDirection textDirection) {
    return Text(VerseService().title(run.verse),
        textDirection: textDirection,
        textAlign: TextAlign.center,
        style: Theme.of(ctx).textTheme.titleLarge!.copyWith(
              fontSize: 20.0,
              color: Colors.white,
              shadows: textShadows(),
            ));
  }

  @override
  List<Widget> backgroundLayers() {
    final layers = <Widget>[];
    layers.add(levelBackground());
    if (run.verse.image != null) {
      // Use optimized non-blurred background for reference view
      layers.add(imageBackground());
    }
    return layers;
  }

  Center _hintButton(BuildContext ctx) {
    return Center(
        child: Ink(
            decoration: ShapeDecoration(
                color: Colors.grey[800]!.withValues(alpha: 0.24),
                shape: const CircleBorder()),
            child: IconButton(
                iconSize: 28,
                tooltip:
                    '${L10n.of(ctx).t8('Flashcard.hint')} ${kIsWeb ? '⏏️' : '␣'}',
                icon: Icon(
                  Icons.tips_and_updates_rounded,
                  color: Colors.white.withValues(alpha: 0.64),
                ),
                onPressed: onHint)));
  }
}

/// Private widget that handles animated hint transitions
/// Maintains animation state across parent rebuilds via StatefulWidget
class _AnimatedHintsContent extends StatefulWidget {
  final Set<FlashcardHint>? hinting;
  final FlashcardRun run;
  final TextDirection textDirection;
  final CurrentAccount account;
  final List<Shadow> textShadows;

  const _AnimatedHintsContent({
    required this.hinting,
    required this.run,
    required this.textDirection,
    required this.account,
    required this.textShadows,
  });

  @override
  State<_AnimatedHintsContent> createState() => _AnimatedHintsContentState();
}

class _AnimatedHintsContentState extends State<_AnimatedHintsContent>
    with TickerProviderStateMixin {
  late final HintAnimationController _subtitleAnim;
  late final HintAnimationController _tagsAnim;
  late final HintAnimationController _beginningAnim;

  @override
  void initState() {
    super.initState();

    // Create animation controllers
    _subtitleAnim = HintAnimationController(this);
    _tagsAnim = HintAnimationController(this);
    _beginningAnim = HintAnimationController(this);

    // Calculate and set initial visibility state
    final hasSubtitle = VerseService().subtitle(widget.run.verse).isNotEmpty;
    final hasTags = widget.run.verse.tags.isNotEmpty;
    final hints = widget.hinting;

    _subtitleAnim.initialize(
      hasSubtitle && (hints == null || hints.contains(FlashcardHint.subtitle)),
    );
    _tagsAnim.initialize(
      hasTags && (hints == null || hints.contains(FlashcardHint.tags)),
    );
    _beginningAnim.initialize(
      hints != null && hints.contains(FlashcardHint.beginning),
    );
  }

  void _updateControllersFromHints(Set<FlashcardHint>? hints) {
    final hasSubtitle = VerseService().subtitle(widget.run.verse).isNotEmpty;
    final hasTags = widget.run.verse.tags.isNotEmpty;

    _subtitleAnim.updateVisibility(
      hasSubtitle && (hints == null || hints.contains(FlashcardHint.subtitle)),
    );
    _tagsAnim.updateVisibility(
      hasTags && (hints == null || hints.contains(FlashcardHint.tags)),
    );
    _beginningAnim.updateVisibility(
      hints != null && hints.contains(FlashcardHint.beginning),
    );
  }

  @override
  void didUpdateWidget(_AnimatedHintsContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update controllers when hints change
    if (oldWidget.hinting != widget.hinting) {
      _updateControllersFromHints(widget.hinting);
    }
  }

  @override
  void dispose() {
    _subtitleAnim.dispose();
    _tagsAnim.dispose();
    _beginningAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FadeTransition(
          opacity: _subtitleAnim.controller,
          child: _subtitle(context),
        ),
        const SizedBox(height: 6.0, width: double.infinity),
        FadeTransition(
          opacity: _tagsAnim.controller,
          child: _tags(context),
        ),
        const SizedBox(height: 2.0, width: double.infinity),
        FadeTransition(
          opacity: _beginningAnim.controller,
          child: _beginning(),
        ),
      ],
    );
  }

  Widget _subtitle(BuildContext ctx) {
    return Text(
      VerseService().subtitle(widget.run.verse),
      textDirection: widget.textDirection,
      textAlign: TextAlign.center,
      style: Theme.of(ctx).textTheme.titleMedium!.copyWith(
        color: Colors.white,
        shadows: widget.textShadows,
      ),
    );
  }

  Widget _tags(BuildContext ctx) {
    return Wrap(
      spacing: 8.0,
      alignment: WrapAlignment.center,
      children: widget.run.verse.tags.values
          .map(
            (tag) => Chip(
              padding: EdgeInsets.symmetric(vertical: 0.0, horizontal: 4.0),
              side: BorderSide.none,
              label: Text(
                tag ?? '',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              labelStyle: TextStyle(color: Colors.white),
              backgroundColor: widget.run.verse.image != null
                  ? Colors.grey[600]?.withValues(alpha: 0.64)
                  : Colors.grey[500]?.withValues(alpha: 0.38),
            ),
          )
          .toList(),
    );
  }

  Widget _beginning() {
    final p = AppTheme.dark.textTheme.bodyLarge?.copyWith(
      height: 1.5,
      fontSize: 16.0,
      fontFamily: widget.account.font,
      shadows: widget.textShadows,
    );
    return Directionality(
      textDirection: widget.account.languageDirection,
      child: Typogram(
        text: TextService().beginning(widget.run.verse.passage),
        style: p,
        quoteColor: Colors.grey.shade300,
        textAlign: TextAlign.start,
        overflow: TextOverflow.clip,
      ),
    );
  }
}
