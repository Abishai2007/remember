import 'package:flutter/material.dart';
import 'package:remem_me/utils/color.dart';
import 'package:remem_me/widgets/study/study.dart';

class StudyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Study'),
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(child: TextPane()),
      ]),
      bottomNavigationBar:
          BottomAppBar(child: StudyControl(), color: FlatDark.asphalt),
    );
  }
}
