import 'package:flutter/material.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/account_service.dart';
import 'package:remem_me/utils/date.dart';

/// Layout for displaying a verse in a list
class VerseTile extends StatelessWidget {
  final Verse verse;
  final void Function()? onTap;
  final void Function()? onLongPress;
  final Color? tileColor;
  final Widget? verseBadge;

  const VerseTile(
      {Key? key,
      required this.verse,
      this.onTap,
      this.onLongPress,
      this.tileColor,
      this.verseBadge})
      : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return GestureDetector(
        onTap: () => onTap!(),
        onLongPress: () => onLongPress!(),
        child: ListTile(
            tileColor: tileColor,
            leading:
                SizedBox.fromSize(size: Size.square(48.0), child: verseBadge),
            title: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // _indicator(ctx, verse.level),
                  Expanded(
                      child: Column(
                    children: <Widget>[
                      _description(ctx, verse),
                      _tags(ctx, verse),
                      Divider(
                          thickness: 1.0,
                          height: 1.0,
                          color: Theme.of(ctx).backgroundColor)
                    ],
                  ))
                ])));
  }

  Widget _tags(BuildContext ctx, Verse verse) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: verse.tags.values
          .map((tag) => Flexible(
              child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).backgroundColor,
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(4.0),
                        topRight: Radius.circular(4.0)),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 2.0, horizontal: 6.0),
                  margin: EdgeInsets.only(left: 6.0),
                  child: Text(tag ?? '',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: Theme.of(ctx).textTheme.overline))))
          .toList(),
    );
  }

  Widget _description(BuildContext ctx, Verse verse) {
    FromToday fromToday = new FromToday(L10n.of(ctx));
    return Container(
        padding: EdgeInsets.fromLTRB(
            0.0, 16.0, 0.0, verse.tags.isEmpty ? 16.0 : 4.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                  child: Column(children: <Widget>[
                Text(_title(verse), style: Theme.of(ctx).textTheme.subtitle1),
                SizedBox(height: 4.0),
                Text(
                  _subTitle(verse),
                  style: Theme.of(ctx).textTheme.bodyText2,
                  overflow: TextOverflow.fade,
                )
              ], crossAxisAlignment: CrossAxisAlignment.start)),
              Column(children: <Widget>[
                Text(verse.source ?? '',
                    style: Theme.of(ctx).textTheme.bodyText2),
                SizedBox(height: 8.0),
                Text(fromToday.format(verse.due)!,
                    style: Theme.of(ctx).textTheme.caption)
              ], crossAxisAlignment: CrossAxisAlignment.end),
            ]));
  }

  String _title(Verse verse) {
    final account = AccountService().current;
    return account.id == verse.accountId && account.topicPreferred
        ? verse.topic ?? ''
        : verse.reference;
  }

  String _subTitle(Verse verse) {
    final account = AccountService().current;
    return account.id == verse.accountId && account.topicPreferred
        ? verse.reference
        : verse.topic ?? '';
  }
}
