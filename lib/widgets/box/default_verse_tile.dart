import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/selection/selection.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/utils/date.dart';

import '../widgets.dart';

/// Layout for displaying a verse in a list
class DefaultVerseTile extends StatelessWidget {
  final Verse verse;

  DefaultVerseTile(this.verse);

  @override
  Widget build(BuildContext ctx) {
    return VerseTile(
          verse: verse,
          onTap: () => {},
          onLongPress: () {},
          tileColor: _tileColor(ctx),
          verseBadge: _verseBadge(ctx),
        );
  }

  Color _tileColor(BuildContext ctx) {
    return Theme.of(ctx).scaffoldBackgroundColor;
  }

  Widget _verseBadge(BuildContext ctx) {
    final layers = <Widget>[];
    layers.add(_placeholder());
    if (verse.image != null) {
      layers.add(_image());
    }
    return ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(4.0)),
        child: Stack(
          children: layers,
        ));
  }

  CachedNetworkImage _image() {
    return CachedNetworkImage(
      imageUrl: verse.image,
    );
  }

  SvgAsset _placeholder() => SvgAsset('app_logo');
}
