import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/undo/undo_cubit.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../../models/undo.dart';

class UndoButton extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<UndoCubit<VerseEntity>, List<Undone<VerseEntity>>>(
        builder: (ctx, undos) => undos.isEmpty
            ? const SizedBox.shrink()
            : IconButton(
                tooltip: L10n.of(ctx).t8('Button.undo'),
                icon: const Icon(Icons.undo_rounded),
                onPressed: () {
                  BlocProvider.of<VersesBloc>(ctx).add(undos.first);
                },
              ));
  }
}
