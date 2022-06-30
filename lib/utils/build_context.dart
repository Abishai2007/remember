import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';
import 'package:url_launcher/url_launcher.dart';


void Function()? launchDocumentation(BuildContext ctx, String l10nKey) {
  return () async {
    final uri =
    Uri.https('doc.remem.me', L10n.of(ctx).t8(l10nKey));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  };
}

ScreenSize screenSize(BuildContext ctx) {
  final screenWidth = MediaQuery.of(ctx).size.width;
  if (screenWidth <= 960) return ScreenSize.small;
  if (screenWidth <= 1280) return ScreenSize.medium;
  return ScreenSize.large;
}

