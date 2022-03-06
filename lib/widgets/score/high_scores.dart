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
            child: ListView.builder(
                itemCount: dayScores.length,
                itemBuilder: (ctx, i) => ListTile(
                      leading: Text((i + 1).toString()),
                      title: Text(dayScores.toList()[i].value.toString()),
                      subtitle: Text(dayScores.toList()[i].key.toString()),
                    )),
          );
        } else {
          return SizedBox.shrink();
        }
      },
    );
  }
}
