import 'package:flutter/material.dart';
import 'package:remem_me/models/verse.dart';
import 'package:remem_me/theme.dart';
import 'package:remem_me/utils/color.dart';
import 'package:remem_me/widgets/animation/animation.dart';

class VerseBadge extends StatefulWidget {
  final Verse verse;
  final void Function() onSelect;
  final bool isSelected;

  const VerseBadge(
      {Key key, @required this.verse, this.onSelect, this.isSelected = false})
      : super(key: key);

  @override
  State<StatefulWidget> createState() => _VerseBadgeState();
}

class _VerseBadgeState extends State<VerseBadge>
    with SingleTickerProviderStateMixin {
  bool imageFailed = false;
  AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 400));
    if (widget.isSelected) {
      _animationController.value = 1.0; // start from reverse
    }
  }


  @override
  Widget build(BuildContext context) {
    return Flipper(
      animationController: _animationController,
      onTap: _flip,
      front: Container(
        decoration: BoxDecoration(
            image: _image(widget.verse),
            color: widget.verse.color ?? Flat.grey,
            borderRadius: BorderRadius.circular(4)),
        padding: EdgeInsets.all(4.0),
        width: double.infinity,
        height: double.infinity,
        child: widget.verse.level > 0
            ? Text(widget.verse.level.toString(),
                style: RememMeTheme.dark.textTheme.overline)
            : SizedBox.shrink(),
      ),
      back: Container(
        decoration: BoxDecoration(
            color: Flat.grey, borderRadius: BorderRadius.circular(4)),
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


  DecorationImage _image(Verse verse) {
    if (verse.image != null && !imageFailed) {
      return DecorationImage(
          image: NetworkImage(verse.image),
          onError: (obj, str) => WidgetsBinding.instance
              .addPostFrameCallback((_) => setState(() => imageFailed = true)));
    } else if (verse.level < 0 || imageFailed) {
      return DecorationImage(
        image: NetworkImage(
            'https://play-lh.googleusercontent.com/YYt71-nFq1xd2BjcAnoEi69pBOvayz9Fc7qN1BPxSB0TiYq7mvHhRonaAV8oYx3tTw=s360'),
      );
    } else {
      return null;
    }
  }


  _flip() {
    if (!widget.isSelected) {
      _animationController.forward().then((_) => widget.onSelect());
    } else {
      _animationController.reverse().then((_) => widget.onSelect());
    }
  }
}
