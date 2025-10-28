import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/blocs/flashcard/flashcard_bloc.dart';
import 'package:remem_me/blocs/flashcard/flashcard_event.dart';
import 'package:remem_me/blocs/flashcard/flashcard_state.dart';
import 'package:remem_me/services/text_service.dart';

import '../../models/models.dart';
import '../../services/verse_service.dart';
import '../../theme.dart';
import '../audio/audio.dart';
import 'flashcard.dart';
import 'hint_animation_controller.dart';
import 'optimized_background_image.dart';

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

  /// Helper to extract hinting from FlashcardState for BlocSelector
  static Set<FlashcardHint>? _selectHinting(FlashcardState state) =>
      state is FlashcardRun ? state.hinting : null;

  /// Helper to determine if a hint should be shown
  /// Returns true if hints is null (all shown) or contains the specific hint
  static bool _shouldShowHint(Set<FlashcardHint>? hints, FlashcardHint hint) {
    return hints == null || hints.contains(hint);
  }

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
                  selector: _selectHinting,
                  builder: (context, hinting) {
                    return _AnimatedHintsContent(
                      hinting: hinting,
                      run: run,
                      textDirection: textDirection,
                      account: account,
                      textShadows: _textShadowsForHinting(hinting),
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

  Widget _source() {
    return BlocSelector<FlashcardBloc, FlashcardState, Set<FlashcardHint>?>(
      bloc: bloc,
      selector: _selectHinting,
      builder: (context, hinting) {
        return Text(run.verse.source!,
            textAlign: TextAlign.center,
            style: AppTheme.dark.textTheme.titleMedium!
                .copyWith(color: Colors.white70, shadows: _textShadowsForHinting(hinting)));
      },
    );
  }

  Widget _title(BuildContext ctx, TextDirection textDirection) {
    return BlocSelector<FlashcardBloc, FlashcardState, Set<FlashcardHint>?>(
      bloc: bloc,
      selector: _selectHinting,
      builder: (context, hinting) {
        return Text(
          VerseService().title(run.verse),
          textDirection: textDirection,
          textAlign: TextAlign.center,
          style: Theme.of(ctx).textTheme.titleLarge!.copyWith(
            fontSize: 20.0,
            color: Colors.white,
            shadows: _textShadowsForHinting(hinting),
          ),
        );
      },
    );
  }

  @override
  List<Shadow> textShadows() {
    return _textShadowsForHinting(run.hinting);
  }

  /// Helper method that calculates text shadows based on hint visibility
  /// Takes hinting as a parameter to allow reactive updates from BlocSelector
  List<Shadow> _textShadowsForHinting(Set<FlashcardHint>? hinting) {
    if (run.verse.image == null) return [];

    // Match _AnimatedImageBackground visibility logic
    final isHintControlled = FlashcardBloc.shouldShowImageAsHint(run.box, run.discrete);

    if (isHintControlled) {
      // Only show shadows when image hint is visible
      final shouldShow = _shouldShowHint(hinting, FlashcardHint.image);
      return shouldShow ? super.textShadows() : [];
    }

    // Not hint-controlled, always show shadows
    return super.textShadows();
  }

  @override
  List<Widget> backgroundLayers() {
    final layers = <Widget>[];
    layers.add(levelBackground());

    // Add animated image layer when image exists
    // The animation controller handles visibility via fade in/out
    if (run.verse.image != null) {
      layers.add(_AnimatedImageBackground(
        key: ValueKey('image_anim_${run.verse.id}'),
        bloc: bloc,
        run: run,
        imageUrl: run.verse.image!,
        placeholderColor: run.verse.color ?? AppColor.base,
      ));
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
      hasSubtitle && FlashcardReference._shouldShowHint(hints, FlashcardHint.subtitle),
    );
    _tagsAnim.initialize(
      hasTags && FlashcardReference._shouldShowHint(hints, FlashcardHint.tags),
    );
    _beginningAnim.initialize(
      hints != null && hints.contains(FlashcardHint.beginning),
    );
  }

  void _updateControllersFromHints(Set<FlashcardHint>? hints) {
    final hasSubtitle = VerseService().subtitle(widget.run.verse).isNotEmpty;
    final hasTags = widget.run.verse.tags.isNotEmpty;

    _subtitleAnim.updateVisibility(
      hasSubtitle && FlashcardReference._shouldShowHint(hints, FlashcardHint.subtitle),
    );
    _tagsAnim.updateVisibility(
      hasTags && FlashcardReference._shouldShowHint(hints, FlashcardHint.tags),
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
      fontFamilyFallback: AppTheme.fallbackFor(widget.account.font),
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

/// Animated image background widget that fades in/out based on hint state
class _AnimatedImageBackground extends StatefulWidget {
  final FlashcardBloc bloc;
  final FlashcardRun run;
  final String imageUrl;
  final Color? placeholderColor;

  const _AnimatedImageBackground({
    super.key,
    required this.bloc,
    required this.run,
    required this.imageUrl,
    this.placeholderColor,
  });

  @override
  State<_AnimatedImageBackground> createState() =>
      _AnimatedImageBackgroundState();
}

class _AnimatedImageBackgroundState extends State<_AnimatedImageBackground>
    with SingleTickerProviderStateMixin {
  late final HintAnimationController _imageAnim;
  late final bool _isHintControlled;

  @override
  void initState() {
    super.initState();

    _imageAnim = HintAnimationController(this);

    // Determine if image should be controlled by hints
    _isHintControlled = FlashcardBloc.shouldShowImageAsHint(widget.run.box, widget.run.discrete);

    // Calculate initial visibility
    // Read from bloc.state to get current hint state, not widget.run which may be stale
    final bool initiallyVisible;
    if (_isHintControlled) {
      // Hint-controlled: shown if hinting==null or contains image hint
      final currentState = widget.bloc.state;
      final hints = currentState is FlashcardRun ? currentState.hinting : null;
      initiallyVisible = FlashcardReference._shouldShowHint(hints, FlashcardHint.image);
    } else {
      // Not hint-controlled: always visible
      initiallyVisible = true;
    }

    _imageAnim.initialize(initiallyVisible);
  }

  @override
  void dispose() {
    _imageAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FlashcardBloc, FlashcardState, Set<FlashcardHint>?>(
      bloc: widget.bloc,
      selector: FlashcardReference._selectHinting,
      builder: (context, hinting) {
        // Update visibility when hints change
        final bool shouldShow;
        if (_isHintControlled) {
          // Hint-controlled: check hint state
          shouldShow = FlashcardReference._shouldShowHint(hinting, FlashcardHint.image);
        } else {
          // Not hint-controlled: always visible
          shouldShow = true;
        }

        _imageAnim.updateVisibility(shouldShow);

        return FadeTransition(
          opacity: _imageAnim.controller,
          child: OptimizedBackgroundImage(
            key: ValueKey('regular_${widget.imageUrl}'),
            imageUrl: widget.imageUrl,
            isBlurred: false,
            fit: BoxFit.cover,
            placeholderColor: widget.placeholderColor,
          ),
        );
      },
    );
  }
}
