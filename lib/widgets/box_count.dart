import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';

class BoxCount extends StatelessWidget {
  final BoxTab tab;

  const BoxCount({Key key, this.tab}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
        builder: (ctx, FilteredVersesState state) =>
            Text(state is FilteredVersesLoadSuccess ? state.boxes[tab].length.toString() : ''));
  }
}
