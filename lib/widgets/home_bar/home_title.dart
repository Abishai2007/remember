import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/blocs.dart';


class HomeTitle extends StatelessWidget {
  const HomeTitle({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
          builder: (ctx, filteredState) {
        if (filteredState is FilteredVersesSuccess &&
            filteredState.activeFilter!.query.isNotEmpty) {
          return Text('«${filteredState.activeFilter!.query}»');
        } else if (di<CurrentAccount>().state != null) {
          return Text(di<CurrentAccount>().state!.name);
        } else {
          return Text(L10n.of(ctx).t8('App.name'));
        }
      });
}
