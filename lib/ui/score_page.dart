import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/bloc/score_bloc.dart';
import 'package:remem_me/model/score.dart';
import 'package:remem_me/ui/empty.dart';
import 'package:remem_me/util/theme.dart';

import '../l10n.dart';
import 'loading.dart';

/// Navigation endpoint for score
/// Creates a ScoreScreen
/// Provides a bloc that can be injected to the ScoreScreen
class ScorePage extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Provider<ScoreBloc>(
      create: (context) => ScoreBloc(Provider.of<PreferenceBloc>(context)),
      dispose: (context, value) => value.dispose(),
      child: _ScoreScreen(),
    );
  }
}

/// Screen for viewing and managing a list of scores
class _ScoreScreen extends StatelessWidget {
  ScoreBloc _bloc(BuildContext ctx) {
    return Provider.of<ScoreBloc>(ctx);
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(
        title: Text(L10ns.of(ctx).translate('menu_scores')),
        backgroundColor: RememMeTheme.appColor,
      ),
      body: Container(margin: EdgeInsets.all(16.0), child: _content(ctx)),
    );
  }

  Widget _content(BuildContext ctx) {
    return StreamBuilder(
      stream: _bloc(ctx).list$,
      builder: (BuildContext ctx, AsyncSnapshot<List<Score>> snapshot) {
        return snapshot.hasData ? _listWidget(ctx, snapshot.data) : Loading();
      },
    );
  }

  Widget _listWidget(BuildContext ctx, List<Score> scores) {
    return scores.length > 0
        ? ListView.builder(
      itemCount: scores.length,
      itemBuilder: (ctx, itemPosition) {
        Score score = scores[itemPosition];
        return _scoreItem(ctx, score);
      },
    )
        : Empty();
  }

  Widget _scoreItem(BuildContext ctx, Score score) {
    return ListTile(
      leading: Text('1'),
      title: Text('${score.sum}'),
      trailing: Text('${score.day}'),
    );
  }
}
