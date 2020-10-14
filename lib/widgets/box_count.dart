import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/ordered_verses/ordered_verses.dart';

class BoxCount<T extends OrderedVersesBloc> extends StatelessWidget {

  const BoxCount({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<T, OrderedVersesState>(
        builder: (ctx, OrderedVersesState state) =>
            Text(state is OrderSuccess ? state.verses.length.toString() : ''));
  }
}
