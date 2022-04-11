import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';

class HomeTitle extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AccountsBloc, EntitiesState<AccountEntity>>(
          builder: (ctx, accountsState) {
        return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
            builder: (ctx, filteredState) {
          if (filteredState is FilteredVersesLoadSuccess &&
              filteredState.activeFilter!.query.isNotEmpty) {
            return Text('«${filteredState.activeFilter!.query}»');
          } else if (inject<CurrentAccount>().state.next != null) {
            return Text(inject<CurrentAccount>().state.next!.name);
          } else {
            return Text(L10n.of(ctx).t8('App.title'));
          }
        });
      });
}
