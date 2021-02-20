import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/widgets.dart';


class VersesList extends StatelessWidget {
  const VersesList({Key key, @required this.verses}) : super(key: key);

  final List<Verse> verses;

  @override
  Widget build(BuildContext ctx) {
    return ListView.builder(
      itemCount: verses.length,
      itemBuilder: (BuildContext context, int index) {
        final verse = verses[index];
        return VerseTile(
          verse: verse,
        );
      },
    );
  }
}
