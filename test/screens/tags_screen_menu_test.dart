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
      expect(actions.contains(TagMenuAction.unsubscribe), true);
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

    test('Unsubscribe action has correct icon', () {
      expect(TagMenuAction.unsubscribe.icon, Icons.link_off_rounded);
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
              expect(TagMenuAction.unsubscribe.l10nKey(context), 'Tag.endSubscription');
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

  group('Tag State Detection for Menu Logic', () {
    test('Tag with originId is identified as subscription', () {
      final subscribedTag = TagEntity(
        'Subscribed Tag',
        id: 1,
        modified: 0,
        accountId: 1,
        originId: 999,
      );

      expect(subscribedTag.isFromSubscription, true);
      expect(subscribedTag.published, false);
      // Menu logic uses isFromSubscription to show unsubscribe instead of delete
    });

    test('Tag with published flag is identified as published', () {
      final publishedTag = TagEntity(
        'Published Tag',
        id: 1,
        modified: 0,
        accountId: 1,
        published: true,
      );

      expect(publishedTag.published, true);
      expect(publishedTag.isFromSubscription, false);
      // Menu logic uses published to hide delete option (must unpublish first)
    });

    test('Tag without originId or published flag is local/unpublished', () {
      final localTag = TagEntity(
        'Local Tag',
        id: 1,
        modified: 0,
        accountId: 1,
      );

      expect(localTag.published, false);
      expect(localTag.isFromSubscription, false);
      // Menu logic shows delete option for local tags
    });

    test('Subscribed tag uses unsubscribe action, not delete', () {
      // This verifies the unsubscribe action exists and is distinct from delete
      expect(TagMenuAction.unsubscribe, isNot(TagMenuAction.delete));
      expect(TagMenuAction.unsubscribe.icon, Icons.link_off_rounded);
      expect(TagMenuAction.delete.icon, Icons.delete_rounded);
    });
  });

  group('Action Semantic Differentiation', () {
    test('Update and UpdateCollection serve different purposes', () {
      // update: editing published deck metadata (name, description, etc.)
      // updateCollection: syncing subscribed collection with publisher updates
      // These must be distinct actions with different icons to avoid user confusion

      expect(TagMenuAction.update, isNot(TagMenuAction.updateCollection));
      expect(TagMenuAction.update.icon, isNot(TagMenuAction.updateCollection.icon));
    });

    test('Delete and Unsubscribe serve different purposes', () {
      // delete: permanently removes a local/unpublished tag
      // unsubscribe: ends subscription but keeps local copy of verses
      // These must be distinct actions with different icons

      expect(TagMenuAction.delete, isNot(TagMenuAction.unsubscribe));
      expect(TagMenuAction.delete.icon, isNot(TagMenuAction.unsubscribe.icon));
    });

    test('Publish and Unpublish are inverse operations', () {
      // publish: makes a local tag available as a public collection
      // unpublish: removes a collection from public availability
      // Both use public icon variants to show relationship

      expect(TagMenuAction.publish.icon, Icons.public_rounded);
      expect(TagMenuAction.unpublish.icon, Icons.public_off_rounded);
    });
  });
}
