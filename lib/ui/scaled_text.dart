import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/preference_bloc.dart';

class ScaledText extends StatelessWidget {
  const ScaledText(this.text, { this.style });

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext ctx) {
    final factor$ =
        BlocProvider.of<PreferenceBloc>(ctx).getDouble$('prefTextScaleFactor');
    return StreamBuilder(
      stream: factor$,
      builder: (context, snapshot) => Text(
        text,
        style: style,
        textScaleFactor: snapshot.hasData ? snapshot.data : 1.0,
      ),
    );
  }
}
