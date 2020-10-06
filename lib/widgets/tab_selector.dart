import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/models/models.dart';
import 'package:verses_app_core/verses_app_core.dart';

import '../l10n.dart';

class TabSelector extends StatelessWidget {
  final AppTab activeTab;
  final Function(AppTab) onTabSelected;

  TabSelector({
    Key key,
    @required this.activeTab,
    @required this.onTabSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      key: ArchSampleKeys.tabs,
      currentIndex: AppTab.values.indexOf(activeTab),
      onTap: (index) => onTabSelected(AppTab.values[index]),
      items: AppTab.values.map((tab) {
        return BottomNavigationBarItem(
          icon: Icon(
            tab == AppTab.verses ? Icons.list : Icons.show_chart,
            key: tab == AppTab.verses
                ? ArchSampleKeys.verseTab
                : ArchSampleKeys.scoresTab,
          ),
          title: Text(tab == AppTab.scores
              ? L10ns.of(context).t8('scores')
              : L10ns.of(context).t8('all_verses')),
        );
      }).toList(),
    );
  }
}
