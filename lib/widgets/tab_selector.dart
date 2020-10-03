import 'package:flutter/material.dart';
import 'package:remem_me/blocs/tab/tab_state.dart';
import 'package:remem_me/widgets/widgets.dart';

import '../localization.dart';

class TabSelector extends StatelessWidget {
  final TabState activeTab;
  final Function(TabState) onTabSelected;

  TabSelector({
    Key key,
    @required this.activeTab,
    @required this.onTabSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      key: RememMeKeys.tabs,
      currentIndex: TabState.values.indexOf(activeTab),
      onTap: (index) => onTabSelected(TabState.values[index]),
      items: TabState.values.map((tab) {
        return BottomNavigationBarItem(
          icon: Icon(
            tab == TabState.NEW ? Icons.list : Icons.show_chart,
            key: tab == TabState.NEW
                ? RememMeKeys.verseTab
                : RememMeKeys.statsTab,
          ),
          title: Text(tab == TabState.DUE
              ? RememMeLocalizations.of(context).stats
              : RememMeLocalizations.of(context).verses),
        );
      }).toList(),
    );
  }
}