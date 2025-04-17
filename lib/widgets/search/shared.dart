import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';

import '../../models/models.dart';


class Shared extends StatelessWidget {
  final Iterable<Verse> verses;

  const Shared(this.verses, {super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FilteredVersesBloc, FilteredVersesState>(
        builder: (ctx, filteredState) {
      final shared =
          (filteredState as FilteredVersesSuccess).sharedFilter.shared;
      return ListTile(
        enabled: verses.isNotEmpty,
        leading: _leadingIcon(shared),
        trailing: Text(verses.length.toString()),
        title: Text(L10n.of(ctx).t8('Filter.shared')),
        onTap: () {
          (BlocProvider.of<FilteredVersesBloc>(ctx))
              .add(SharedFilterUpdated(_toggleTap(shared)));
        },
        onLongPress: () {
          (BlocProvider.of<FilteredVersesBloc>(ctx))
              .add(SharedFilterUpdated(_toggleLongPress(shared)));
        },
      );
    });
  }

  Widget _leadingIcon(bool? shared) {
    return Icon(shared != null
        ? shared
            ? Icons.visibility_rounded
            : Icons.visibility_off_outlined
        : Icons.visibility_outlined);
  }

  bool? _toggleLongPress(bool? shared) {
    return false;
  }

  bool? _toggleTap(bool? shared) {
    return shared == null ? true : null;
  }
}
