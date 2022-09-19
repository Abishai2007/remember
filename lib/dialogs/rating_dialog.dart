import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/services/rating_service.dart';
import 'package:url_launcher/url_launcher.dart';


class RatingDialog extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    final navigator = Navigator.of(ctx);
    return AlertDialog(
      title: Text(
        L10n.of(ctx).t8('Rating.title'),
      ),
      content: Text(L10n.of(ctx).t8('Rating.message')),
      actions: [
        TextButton(
            style: TextButton.styleFrom(
              primary: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.64),
            ),
            onPressed: () async {
              await RatingService().markRatingDone();
              navigator.pop();
            },
            child: Text(L10n.of(ctx).t8('Button.no').toUpperCase(),
                textAlign: TextAlign.end)),
        TextButton(
            style: TextButton.styleFrom(
              primary: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.64),
            ),
            onPressed: () async {
              await RatingService().postponeRating();
              navigator.pop();
            },
            child: Text(L10n.of(ctx).t8('Button.later').toUpperCase(),
                textAlign: TextAlign.end)),
        TextButton(
            onPressed: () async {
              final uri = await RatingService().uriStore();
              if (!await launchUrl(uri)) {
                throw MessageException({
                  'messages': ['Could not launch $uri.']
                });
              } else {
                await RatingService().markRatingDone();
              }
              navigator.pop();
            },
            child: Text(L10n.of(ctx).t8('Button.ok').toUpperCase(),
                textAlign: TextAlign.end)),
      ],
    );
  }



}
