import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';

class RetractButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
          final _state = state as LineUp;
          return IconButton(
              onPressed: _state.revealed.word > -1
                  ? () {
                BlocProvider.of<StudyBloc>(ctx).add(Retracted());
              }
                  : null,
              icon: Icon(Icons.backspace_outlined));
        });
  }
}