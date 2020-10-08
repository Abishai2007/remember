import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';

class ListSize extends StatelessWidget {
  final TabState tab;

  const ListSize({Key key, this.tab}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
        builder: (ctx, FilteredVersesState state) =>
            Text(state is FilteredVersesLoadSuccess ? state.lists[tab].length.toString() : ''));
  }
}
