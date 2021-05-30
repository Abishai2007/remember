import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/study/study.dart';
import 'package:remem_me/utils/color.dart';
import 'package:remem_me/widgets/study/study.dart';

class StudyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudyBloc, StudyState>(
        builder: (BuildContext ctx, StudyState state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(state != null ? state?.lines[0][0] : 'Study'),
            ),
            body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: TextPane()),
            ]),
            bottomNavigationBar:
            BottomAppBar(child: StudyControl(), color: FlatDark.asphalt),
          );
        });
  }
}
