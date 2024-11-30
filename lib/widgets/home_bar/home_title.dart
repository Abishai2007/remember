import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';

class HomeTitle extends StatelessWidget {
  const HomeTitle({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
          builder: (ctx, filteredState) {
        if (filteredState is FilteredVersesSuccess &&
            filteredState.queryFilter.query.isNotEmpty) {
          return Text('«${filteredState.queryFilter.query}»');
        } else if (I<CurrentAccount>().state != null) {
          return Text(I<CurrentAccount>().state!.name +
              (I<AuthBloc>().state is AccessLocal
                  ? ' (${L10n.of(ctx).t8('Account.local')})'
                  : ''));
        } else {
          return Text(L10n.of(ctx).t8('App.name'));
        }
      });
}
