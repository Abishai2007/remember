import 'package:flutter/material.dart';
import 'package:remem_me/models/verse.dart';
import 'package:remem_me/theme.dart';
import 'package:remem_me/utils/color.dart';
import 'package:remem_me/widgets/animation/animation.dart';

class VerseBadge extends StatelessWidget {
  final Verse verse;
  final void Function() onSelect;

  const VerseBadge({Key key, @required this.verse, this.onSelect}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Flipper(
      onForward: onSelect,
      onReverse: onSelect,
      front: Container(
        decoration: BoxDecoration(
          color: verse.color,
          borderRadius: BorderRadius.circular(4)),
        padding: EdgeInsets.all(4.0),
        width: double.infinity,
        height: double.infinity,
        child: Text(
          verse.level.toString(),
          style: RememMeTheme.dark.textTheme.overline,
        ),
      ),
      back: Container(
        decoration: BoxDecoration(
            color: Flat.grey,
            borderRadius: BorderRadius.circular(4)),
        width: double.infinity,
        height: double.infinity,
        child: Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: 32.0,
        ),
      ),
    );
  }
}
