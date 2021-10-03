import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/widgets/collection/collection.dart';
import 'package:remem_me/widgets/search/search.dart';
import 'package:remem_me/widgets/widgets.dart';

import '../theme.dart';

class CollectionsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<CollectionsBloc, CollectionsState>(
        builder: (BuildContext ctx, CollectionsState state) {
      return Scaffold(
        appBar: _appBar(ctx, state),
        body: CollectionsList(),
        drawer: screenSize(ctx) == ScreenSize.small
            ? NavigationDrawer(nav: BlocProvider.of<NavigationCubit>(ctx))
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      );
    });
  }

  PreferredSizeWidget _appBar(BuildContext ctx, CollectionsState state) {
    return StackedBar(
      base: _titleBar(ctx, state),
      overlay: Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: state.isSearchVisible ? GlobalSearch() : SizedBox.shrink()),
    );
  }

  PreferredSizeWidget _titleBar(BuildContext ctx, CollectionsState state) {
    return AppBar(
      title: CollectionsTitle(),
      actions: [
        Icon(Icons.download_done_rounded),  // todo: only if current account
        Switch(
          value: state.query.importedOnly,
          activeColor: AppTheme.appBar.colorScheme.secondary,
          inactiveThumbColor: AppTheme.light.colorScheme.background,
          onChanged: (value) {
            BlocProvider.of<CollectionsBloc>(ctx).add(CollectionsInitiated(
                state.query.copyWith(importedOnly: value)));
          },
        ),
        IconButton(
          tooltip: L10n.of(ctx)!.t8('Button.search'),
          icon: Icon(Icons.search_rounded),
          onPressed: () {
            BlocProvider.of<CollectionsBloc>(ctx).add(SearchDisplayed(true));
          },
        )
      ],
      bottom: QueryBar(),
    );
  }
}
