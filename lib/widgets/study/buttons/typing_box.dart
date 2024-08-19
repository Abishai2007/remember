import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/services/text_service.dart';
import 'package:repository/repository.dart';

import '../../../theme.dart';

class TypingBox extends StatefulWidget {
  const TypingBox({super.key});

  @override
  State<TypingBox> createState() => _TypingBoxState();
}

class _TypingBoxState extends State<TypingBox> with WidgetsBindingObserver {
  late FocusNode _focusNode;
  late TextEditingController _typingController;

  @override
  void initState() {
    super.initState();
    _typingController = TextEditingController();
    _focusNode = FocusNode();
    _focusNode.requestFocus();
    BlocProvider.of<StudyBloc>(context).stream.distinct((prev, next) {
      return prev is! Typing ||
          next is! Typing ||
          prev.pos.line == next.pos.line;
    }).listen((_) {
      if (_typingController.value.text.length > 500) _typingController.clear();
    });
  }

  @override
  void dispose() {
    _focusNode.ancestors.first.requestFocus();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    print('state = $state');
  }

  @override
  Widget build(BuildContext ctx) {
    return Stack(
      children: [
        _display(ctx),
        Positioned.fill(child: _listener(ctx)),
      ],
    );
  }

  Widget _display(BuildContext ctx) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
      final typing = state as Typing;
      return Container(
          padding: const EdgeInsets.only(left: 8, right: 8),
          constraints: const BoxConstraints(minWidth: 32),
          decoration: BoxDecoration(
            color: typing.isCorrect == null
                ? AppTheme.dark.floatingActionButtonTheme.backgroundColor
                : typing.isCorrect!
                    ? Flat.amber
                    : Flat.indigo,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
          ),
          height: 32,
          child: Center(
              child: Text(
            typing.letters ?? '',
            style: AppTheme.dark.textTheme.labelLarge!.copyWith(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w400,
                fontFamily: di<CurrentAccount>().font),
          )));
    });
  }

  Widget _listener(BuildContext ctx) {
    bool isDictationOn =
        Settings().getBool(Settings.STUDY_DICTATION_ON) ?? true;
    return Opacity(
        opacity: 0.0,
        child: TextField(
            controller: _typingController,
            focusNode: _focusNode,
            showCursor: false,
            enableSuggestions: isDictationOn,
            enableInteractiveSelection: false,
            enableIMEPersonalizedLearning: isDictationOn,
            autocorrect: false,
            obscureText: !isDictationOn,
            keyboardType: TextInputType.text,
            obscuringCharacter: ' ',
            inputFormatters: [
              TextInputFormatter.withFunction(
                  (TextEditingValue oldValue, TextEditingValue newValue) {
                List<String> newWords =
                    TextService().newText(oldValue.text, newValue.text);
                for (var word in newWords) {
                  if (word.isNotEmpty) {
                    BlocProvider.of<StudyBloc>(ctx).add(Typed(letters: word));
                  }
                }
                return isDictationOn ? newValue : const TextEditingValue();
              }),
            ]));
  }
}
