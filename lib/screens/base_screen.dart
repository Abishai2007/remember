import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/beamer/beamer.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/utils/color.dart';
import 'package:remem_me/widgets/navigation/navigation.dart';

class BaseScreen extends StatelessWidget {
  final routerDelegate = BeamerDelegate(
    initialPath: AppLocation.verses,
    locationBuilder: (routeInformation, _) => AppLocation(routeInformation),
  );

  @override
  Widget build(BuildContext ctx) {
    final size = screenSize(ctx);
    switch (size) {
      case ScreenSize.small:
        return _layoutSmall(ctx);
      case ScreenSize.medium:
        return _layoutMedium(ctx, 3);
      case ScreenSize.large:
        return _layoutMedium(ctx, 4);
    }
  }

  Widget _layoutSmall(BuildContext ctx) {
    return Beamer(
      key: appBeamer,
      routerDelegate: routerDelegate,
    );
  }

  Widget _layoutMedium(BuildContext ctx, int flex) {
    return Row(
      children: [
        Expanded(flex: 1, child: Container(
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(width: 1.0, color: AppColor.dark),
          ),
        ),
        child: NavigationDrawer())),
        Expanded(
            flex: flex,
            child: Beamer(
                  key: appBeamer,
                  routerDelegate: routerDelegate,
                ))
      ],
    );
  }
}
