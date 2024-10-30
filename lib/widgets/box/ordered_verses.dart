import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';
import 'package:time_machine/time_machine.dart';

class OrderedVerses extends StatefulWidget {
  static final _log = Logger('OrderedVerses');

  const OrderedVerses({super.key});

  @override
  State<OrderedVerses> createState() => _OrderedVersesState();
}

class _OrderedVersesState extends State<OrderedVerses>
    with AutomaticKeepAliveClientMixin<OrderedVerses> {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<OrderedVersesBloc, OrderedVersesState>(
        builder: (BuildContext ctx, OrderedVersesState state) {
      if (state is OrderInProgress) {
        return const LoadingIndicator();
      } else if (state is OrderSuccess) {
        return StreamBuilder<LocalDate>(
            stream: I<ScoresBloc>().goalReachedStream,  // todo: listen to date change (like FilteredVersesBloc._mapAppResumedToState)
            builder: (ctx, snapshot) {
              return Stack(children: [
                if (state.verses.isEmpty) EmptyList(icon: _icon(ctx)),
                if (snapshot.hasData)
                  ValueListenableBuilder<Box>(
                      valueListenable:
                          I<Settings>().listenable(keys: Settings.VERSES_LIST_TIPS),
                      builder: (context, bx, wdg) {
                        return VersesList(
                            verses: state.verses,
                            createTile: (verse) => SelectableVerseTile(verse),
                            tips: _tips(ctx, state.verses, snapshot.data!));
                      }),
                if (state.isUpdating) const LoadingIndicator(),
              ]);
            });
      } else {
        return EmptyList(icon: _icon(ctx));
      }
    });
  }

  IconData _icon(BuildContext ctx) {
    switch (BlocProvider.of<OrderedVersesBloc>(ctx).box) {
      case VerseBox.NEW:
        return Icons.inbox_rounded;
      case VerseBox.DUE:
        return Icons.check_box_outline_blank_rounded;
      case VerseBox.KNOWN:
      default:
        return Icons.check_box_rounded;
    }
  }

  List<Tip> _tips(BuildContext ctx, List<Verse> verses, LocalDate goalReached) {
    final s = I<Settings>();
    final tipIconColor =  Theme.of(ctx).disabledColor;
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
          if ((s.getBool(Settings.TIP_VERSE_SELECT) ?? true) &&
              verses.isNotEmpty)
            Tip(
                settingKey: Settings.TIP_VERSE_SELECT,
                icon: Icon(Icons.arrow_downward_rounded, color: tipIconColor),
                l10nKey: 'Tip.verse.select'),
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
          if ((s.getBool(Settings.TIP_VERSE_SELECT) ?? true) &&
              verses.isNotEmpty)
            Tip(
                settingKey: Settings.TIP_VERSE_SELECT,
                icon: Icon(Icons.arrow_downward_rounded, color: tipIconColor),
                l10nKey: 'Tip.verse.select'),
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
                icon: SvgAsset('cards_filled',
                    height: 20.0, color: tipIconColor),
                l10nKey: 'Tip.known.action'),
          if ((s.getBool(Settings.TIP_VERSE_SELECT) ?? true) &&
              verses.isNotEmpty)
            Tip(
                settingKey: Settings.TIP_VERSE_SELECT,
                icon: Icon(Icons.arrow_downward_rounded, color: tipIconColor),
                l10nKey: 'Tip.verse.select'),
        ];
      default:
        return const [];
    }
  }

  @override
  bool get wantKeepAlive => true;
}
