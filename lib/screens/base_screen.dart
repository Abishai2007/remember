import 'package:beamer/beamer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/beamer/beamer.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/utils/color.dart';
import 'package:remem_me/widgets/navigation/navigation.dart';
import 'package:repository_core/repository_core.dart';

class BaseScreen extends StatelessWidget {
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
      routerDelegate: routerDelegate(ctx),
    );
  }

  Widget _layoutMedium(BuildContext ctx, int flex) {
    return Row(
      children: [
        Expanded(
            flex: 1,
            child: Container(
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
              routerDelegate: routerDelegate(ctx),
            ))
      ],
    );
  }

  BeamerDelegate routerDelegate(BuildContext ctx) {
    return BeamerDelegate(
      initialPath: AppLocation.verses,
      locationBuilder: (routeInformation, _) => AppLocation(routeInformation,
          versesBloc: BlocProvider.of<VersesBloc>(ctx),
          scoresBloc: BlocProvider.of<ScoresBloc>(ctx),
          versesRepository: RepositoryProvider.of<VersesRepository>(ctx)),
    );
  }
}
