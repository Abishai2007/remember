import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository/repository.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:remem_me/widget_keys.dart';

class TotalScores extends StatelessWidget {
  TotalScores({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      builder: (context, state) {
        if (state is EntitiesLoadInProgress<ScoreEntity>) {
          return LoadingIndicator(
            key: RememMeKeys.scoresLoadInProgressIndicator,
          );
        } else if (state is ScoresLoadSuccess) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: 24.0),
                  child: Text(
                    state.totalScore.toString(),
                    style: Theme.of(ctx)
                        .textTheme
                        .headlineMedium!
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    L10n.of(context).t8('Scores.total.summary'),
                    style: Theme.of(context).textTheme.headline6,
                  ),
                ),
              ],
            ),
          );
        } else {
          return Container(key: RememMeKeys.emptyScoresContainer);
        }
      },
    );
  }
}
