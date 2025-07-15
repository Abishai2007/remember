import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../../models/models.dart';
import '../widgets.dart';

/// Provides tips for different verse list contexts
class VersesTipsProvider {
  static List<Tip> getGeneralTips(BuildContext ctx, List<Verse> verses) {
    final s = I<Settings>();
    final tipIconColor = Theme.of(ctx).disabledColor;
    return [
      if ((s.getBool(Settings.TIP_ACCOUNT_LOCAL) ?? true) &&
          I<AuthBloc>().state is AccessLocal)
        Tip(
            settingKey: Settings.TIP_ACCOUNT_LOCAL,
            icon: Icon(Icons.cloud_off_rounded, color: tipIconColor),
            l10nKey: 'Tip.user.local'),
      if ((s.getBool(Settings.TIP_VERSE_SELECT) ?? true) && verses.isNotEmpty)
        Tip(
            settingKey: Settings.TIP_VERSE_SELECT,
            icon: Icon(Icons.arrow_downward_rounded, color: tipIconColor),
            l10nKey: 'Tip.verse.select'),
    ];
  }

  static List<Tip> getBoxTips(
      BuildContext ctx, List<Verse> verses, LocalDate? goalReached) {
    final s = I<Settings>();
    final tipIconColor = Theme.of(ctx).disabledColor;
    final generalTips = getGeneralTips(ctx, verses);

    switch (BlocProvider.of<OrderedVersesBloc>(ctx).box) {
      case VerseBox.NEW:
        return [
          if ((s.getBool(Settings.TIP_NEW_EMPTY) ?? true) && verses.isEmpty)
            Tip(
                settingKey: Settings.TIP_NEW_EMPTY,
                icon: Icon(Icons.add_rounded, color: tipIconColor),
                l10nKey: 'Tip.new.empty'),
          if ((s.getBool(Settings.TIP_NEW_ACTION) ?? true) && verses.isNotEmpty)
            Tip(
                settingKey: Settings.TIP_NEW_ACTION,
                icon: Icon(Icons.school_rounded, color: tipIconColor),
                l10nKey: 'Tip.new.action'),
          ...generalTips
        ];
      case VerseBox.DUE:
        return [
          if ((s.getBool(Settings.TIP_DUE_DONE) ?? true) &&
              goalReached == DateService().today)
            Tip(
                settingKey: Settings.TIP_DUE_DONE,
                icon: Icon(Icons.check_box_rounded, color: tipIconColor),
                l10nKey: 'Tip.due.done'),
          if ((s.getBool(Settings.TIP_DUE_EMPTY) ?? true) &&
              verses.isEmpty &&
              goalReached != DateService().today)
            Tip(
                settingKey: Settings.TIP_DUE_EMPTY,
                icon: Icon(Icons.inbox_rounded, color: tipIconColor),
                l10nKey: 'Tip.due.empty'),
          if ((s.getBool(Settings.TIP_DUE_ACTION) ?? true) &&
              verses.isNotEmpty &&
              I<CurrentAccount>().dailyGoal > 0 &&
              goalReached != DateService().today)
            Tip(
                settingKey: Settings.TIP_DUE_ACTION,
                icon: SvgAsset('cards_outline',
                    height: 20.0, color: tipIconColor),
                l10nKey: 'Tip.due.action'),
          ...generalTips
        ];
      case VerseBox.KNOWN:
        return [
          if ((s.getBool(Settings.TIP_KNOWN_EMPTY) ?? true) && verses.isEmpty)
            Tip(
                settingKey: Settings.TIP_KNOWN_EMPTY,
                icon: Icon(Icons.arrow_back_rounded, color: tipIconColor),
                l10nKey: 'Tip.known.empty'),
          if ((s.getBool(Settings.TIP_KNOWN_ACTION) ?? true) &&
              verses.isNotEmpty)
            Tip(
                settingKey: Settings.TIP_KNOWN_ACTION,
                icon:
                    SvgAsset('cards_filled', height: 20.0, color: tipIconColor),
                l10nKey: 'Tip.known.action'),
          ...generalTips
        ];
      default:
        return generalTips;
    }
  }

  static List<Tip> getCollectionTips(BuildContext ctx, List<Verse> verses) {
    final s = I<Settings>();
    final tipIconColor = Theme.of(ctx).disabledColor;
    return [
      if ((s.getBool(Settings.TIP_COLLECTION_VERSE) ?? true) &&
          verses.isNotEmpty)
        Tip(
            settingKey: Settings.TIP_COLLECTION_VERSE,
            icon: Icon(Icons.school_rounded, color: tipIconColor),
            l10nKey: 'Tip.collection.verse'),
    ];
  }
}
