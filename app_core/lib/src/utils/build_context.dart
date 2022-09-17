import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n.dart';
import '../models/models.dart';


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

