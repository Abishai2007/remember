import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/services/score_service.dart';
import 'package:repository/repository.dart';

import '../../blocs/blocs.dart';
import '../widgets.dart';

class HighScores extends StatelessWidget {
  HighScores({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScoresBloc, EntitiesState<ScoreEntity>>(
      builder: (context, state) {
        if (state is EntitiesLoadInProgress<ScoreEntity>) {
          return LoadingIndicator();
        } else if (state is ScoresLoadSuccess) {
          final dayScores = ScoreService().sortByHighest(
              ScoreService().dayScores(state.entities).entries.toList());
          return Center(
            child: ListView.separated(
              itemCount: dayScores.length,
              itemBuilder: (ctx, i) => Row(
                children: [
                  Text(
                    (i + 1).toString(),
                    style: Theme.of(ctx).textTheme.headline4!.copyWith(
                        color: Theme.of(ctx).textTheme.headline3!.color),
                  ),
                  Text(
                    dayScores.toList()[i].value.toString(),
                    style: Theme.of(ctx).textTheme.headline4!.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    DateService().format2Lines(dayScores.toList()[i].key),
                    style: Theme.of(ctx).textTheme.subtitle1,
                  ),
                ],
              ),
              separatorBuilder: (ctx, i) => Divider(thickness: 1),
            ),
          );
        } else {
          return SizedBox.shrink();
        }
      },
    );
  }


}
