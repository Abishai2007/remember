import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';

import '../../theme.dart';

class ReplicationButton extends StatelessWidget {
  const ReplicationButton({
    super.key,
    required this.onDone,
  });

  final void Function() onDone;

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<ReplicationBloc, ReplicationState>(
        builder: (context, state) {
      if (state is ReplicationInProgress) {
        return SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ));
      } else {
        return Material(
            color: Colors.transparent,
            child: Tooltip(
              message: L10n.of(ctx).t8('Button.sync'),
              child: InkWell(
                  splashColor: AppTheme.dark.splashColor,
                  highlightColor: Colors.transparent,
                  onTap: () {
                    ctx.read<ReplicationBloc>().add(const RplStarted());
                    onDone();
                  },
                  onLongPress: () {
                    ctx
                        .read<ReplicationBloc>()
                        .add(const RplStarted(all: true));
                    onDone();
                  },
                  child: Icon(
                      state is ReplicationAuthSuspended
                          ? Icons.sync_lock
                          : state is ReplicationDirty
                              ? Icons.sync_rounded
                              : state is ReplicationFailure
                                  ? Icons.sync_problem_rounded
                                  : Icons.refresh_rounded,
                      color: Colors.white)),
            ));
      }
    });
  }
}
