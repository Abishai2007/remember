import 'package:flutter/material.dart';
import 'package:launch_review/launch_review.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/services/rating_service.dart';

class RatingDialog extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
      title: Text(
        L10n.of(ctx)!.t8('Rating.title'),
      ),
      content: Text(L10n.of(ctx)!.t8('Rating.message')),
      actions: [
        TextButton(
            style: TextButton.styleFrom(
              primary: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.64),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              RatingService().markRatingDone();
            },
            child: Text(L10n.of(ctx)!.t8('Button.no').toUpperCase(),
                textAlign: TextAlign.end)),
        TextButton(
            style: TextButton.styleFrom(
              primary: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.64),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              RatingService().postponeRating();
            },
            child: Text(L10n.of(ctx)!.t8('Button.later').toUpperCase(),
                textAlign: TextAlign.end)),
        TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              LaunchReview.launch(
                  iOSAppId: '1600128209', androidAppId: 'me.remem.app');
              RatingService().markRatingDone();
            },
            child: Text(L10n.of(ctx)!.t8('Button.ok').toUpperCase(),
                textAlign: TextAlign.end)),
      ],
    );
  }
}
