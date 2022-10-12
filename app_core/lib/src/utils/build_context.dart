import 'package:flutter/material.dart';
import 'package:repository/repository.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n.dart';
import '../models/models.dart';

void Function()? launchDocumentation(BuildContext ctx, {String path = ''}) {
  return () async {
    final server = Settings().getOrDefault(Settings.DOC_SERVER);
    final doc = L10n.of(ctx).t8('Documentation.path');
    final uri = Uri.parse('$server/$doc$path');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  };
}

ScreenSize screenSize(BuildContext ctx) {
  final screenWidth = MediaQuery.of(ctx).size.width;
  if (screenWidth <= 960) return ScreenSize.small;
  if (screenWidth <= 1280) return ScreenSize.medium;
  return ScreenSize.large;
}
