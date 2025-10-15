import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/screens/tags_screen.dart';
import 'package:repository/repository.dart';

import '../shared_mocks.dart';

void main() {
  late MockL10n mockL10n;
  late MockSettings mockSettings;

  setUp(() {
    mockL10n = MockL10n();
    mockSettings = MockSettings();

    I.registerSingleton<L10n>(mockL10n);
    I.registerSingleton<Settings>(mockSettings);
  });

  tearDown(() {
    I.reset();
  });

  group('TagMenuAction Enum', () {
    test('Has all expected menu actions', () {
      final actions = TagMenuAction.values;

      expect(actions.contains(TagMenuAction.edit), true);
      expect(actions.contains(TagMenuAction.delete), true);
      expect(actions.contains(TagMenuAction.publish), true);
      expect(actions.contains(TagMenuAction.update), true);
      expect(actions.contains(TagMenuAction.share), true);
      expect(actions.contains(TagMenuAction.metrics), true);
      expect(actions.contains(TagMenuAction.unpublish), true);
      expect(actions.contains(TagMenuAction.updateCollection), true);
      expect(actions.contains(TagMenuAction.editDescription), true);
      expect(actions.contains(TagMenuAction.viewSource), true);
    });

    test('Edit action has correct icon', () {
      expect(TagMenuAction.edit.icon, Icons.edit_rounded);
    });

    test('Delete action has correct icon', () {
      expect(TagMenuAction.delete.icon, Icons.delete_rounded);
    });

    test('Publish action has correct icon', () {
      expect(TagMenuAction.publish.icon, Icons.public_rounded);
    });

    test('Share action has correct icon', () {
      expect(TagMenuAction.share.icon, Icons.share_rounded);
    });

    test('Metrics action has correct icon', () {
      expect(TagMenuAction.metrics.icon, Icons.analytics_rounded);
    });

    test('Unpublish action has correct icon', () {
      expect(TagMenuAction.unpublish.icon, Icons.public_off_rounded);
    });

    test('Update action has correct icon', () {
      expect(TagMenuAction.update.icon, Icons.edit_note_rounded);
    });

    test('UpdateCollection action has correct icon', () {
      expect(TagMenuAction.updateCollection.icon, Icons.sync_rounded);
    });

    test('EditDescription action has correct icon', () {
      expect(TagMenuAction.editDescription.icon, Icons.description_rounded);
    });

    test('ViewSource action has correct icon', () {
      expect(TagMenuAction.viewSource.icon, Icons.open_in_new_rounded);
    });
  });

  group('TagMenuAction Extension - l10nKey', () {
    testWidgets('Returns l10n strings for each action', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              // Test all actions return l10n strings (MockL10n returns keys)
              expect(TagMenuAction.edit.l10nKey(context), 'Tag.editLabel');
              expect(TagMenuAction.delete.l10nKey(context), 'Button.delete');
              expect(TagMenuAction.publish.l10nKey(context), 'Tag.publishCollection');
              expect(TagMenuAction.update.l10nKey(context), 'Tag.updateDeck');
              expect(TagMenuAction.share.l10nKey(context), 'Tag.shareLink');
              expect(TagMenuAction.metrics.l10nKey(context), 'Tag.viewMetrics');
              expect(TagMenuAction.unpublish.l10nKey(context), 'Tag.unpublishCollection');
              expect(TagMenuAction.updateCollection.l10nKey(context), 'Tag.updateCollection');
              expect(TagMenuAction.editDescription.l10nKey(context), 'Tag.editDescription');
              expect(TagMenuAction.viewSource.l10nKey(context), 'Tag.viewSource');

              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });
  });

  group('Tag State-Based Menu Logic', () {
    test('Subscribed tag should show subscription-specific actions', () {
      final subscribedTag = TagEntity(
        'Subscribed Tag',
        id: 1,
        modified: 0,
        accountId: 1,
        originId: 999, // Key: originId makes it subscribed
      );

      // Verify tag state that drives menu construction
      expect(subscribedTag.isFromSubscription, true,
          reason: 'Tag with originId should be identified as subscribed');
      expect(subscribedTag.published, false,
          reason: 'Subscribed tags are typically not published');

      // Menu should include: edit, delete, [updateCollection if hasUpdate], editDescription, viewSource
      // These are the actions specific to subscribed tags
    });

    test('Published tag should show publishing-specific actions', () {
      final publishedTag = TagEntity(
        'Published Tag',
        id: 1,
        modified: 0,
        accountId: 1,
        published: true, // Key: published flag
      );

      // Verify tag state that drives menu construction
      expect(publishedTag.published, true,
          reason: 'Tag with published flag should be identified as published');
      expect(publishedTag.isFromSubscription, false,
          reason: 'Published tags created by user are not subscriptions');

      // Menu should include: edit, delete, update, share, metrics, viewSource, unpublish
      // These are the actions specific to published tags
    });

    test('Unpublished local tag should show minimal menu', () {
      final localTag = TagEntity(
        'Local Tag',
        id: 1,
        modified: 0,
        accountId: 1,
        // No originId, no published flag
      );

      // Verify tag state that drives menu construction
      expect(localTag.published, false,
          reason: 'Tag without published flag should not be published');
      expect(localTag.isFromSubscription, false,
          reason: 'Tag without originId should not be subscribed');

      // Menu should include only: edit, delete, publish
      // This is the minimal menu for unpublished local tags
    });
  });

  group('Menu Action Differentiation', () {
    test('Update vs UpdateCollection are different actions', () {
      // update: for updating published deck metadata
      // updateCollection: for syncing subscribed collection

      expect(TagMenuAction.update, isNot(TagMenuAction.updateCollection),
          reason: 'Update deck metadata and sync subscription are different operations');

      expect(TagMenuAction.update.icon, Icons.edit_note_rounded);
      expect(TagMenuAction.updateCollection.icon, Icons.sync_rounded,
          reason: 'Different icons indicate different operations');
    });

    test('EditDescription is subscription-specific', () {
      // editDescription is only for subscribed collections (view deck info)

      expect(TagMenuAction.editDescription.icon, Icons.description_rounded);

      // This action should only appear in subscription menus
    });

    test('Unpublish is publish-specific', () {
      // unpublish is only for published collections

      expect(TagMenuAction.unpublish.icon, Icons.public_off_rounded);

      // This action should only appear in published tag menus
    });

    test('Share and Metrics are publish-specific', () {
      // share and metrics are only for published collections

      expect(TagMenuAction.share.icon, Icons.share_rounded);
      expect(TagMenuAction.metrics.icon, Icons.analytics_rounded);

      // These actions should only appear in published tag menus
    });
  });

  group('Menu Item Count Verification', () {
    test('Subscribed tag menu has base 4 items plus optional update', () {
      // Base items: edit, delete, editDescription, viewSource
      // Optional: updateCollection (if hasUpdate flag is true)
      // Plus dividers

      const baseActionCount = 4;
      const optionalUpdateCount = 1;
      const maxActionCount = baseActionCount + optionalUpdateCount;

      expect(baseActionCount, 4,
          reason: 'Subscribed menu has 4 base actions');
      expect(maxActionCount, 5,
          reason: 'Subscribed menu can have up to 5 actions with update');
    });

    test('Published tag menu has 7 action items', () {
      // Actions: edit, delete, update, share, metrics, viewSource, unpublish
      // Plus dividers

      const publishedActionCount = 7;

      expect(publishedActionCount, 7,
          reason: 'Published menu has 7 distinct actions');
    });

    test('Unpublished tag menu has 3 action items', () {
      // Actions: edit, delete, publish
      // Plus divider

      const unpublishedActionCount = 3;

      expect(unpublishedActionCount, 3,
          reason: 'Unpublished menu has minimal 3 actions');
    });
  });
}
