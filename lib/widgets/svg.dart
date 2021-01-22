import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_svg/flutter_svg.dart';

class SvgAsset extends StatelessWidget {
  final String assetName;
  final double width;
  final double height;
  final BoxFit fit;
  final Color color;
  final AlignmentGeometry alignment;
  final String semanticLabel;

  const SvgAsset(this.assetName,
      {Key key,
      this.width,
      this.height,
      this.fit = BoxFit.contain,
      this.color = Colors.white,
      this.alignment = Alignment.center,
      this.semanticLabel})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return kIsWeb
        ? Image.network('/assets/svg/$assetName.svg',
            width: width,
            height: height,
            fit: fit,
            color: color,
            alignment: alignment,
            semanticLabel: semanticLabel)
        : SvgPicture.asset('assets/svg/$assetName.svg',
            width: width,
            height: height,
            fit: fit,
            color: color,
            alignment: alignment,
            semanticsLabel: semanticLabel);
  }
}
