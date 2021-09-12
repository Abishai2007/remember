import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/widgets/widgets.dart';

class ScoresScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    final size = screenSize(ctx);
    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.of(ctx)!.t8('Scores.title')!),
      ),
      body: Scores(),
      drawer: size == ScreenSize.small
          ? NavigationDrawer(nav: BlocProvider.of<NavigationCubit>(ctx))
          : null,
    );
  }
}
