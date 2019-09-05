import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/preference.dart';


class PreferencePage extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return StreamBuilder(
      stream: BlocProvider.of<PreferenceBloc>(ctx).listAll$,
      builder: (BuildContext ctx,
          AsyncSnapshot<List<Preference>> snapshot) {
        return snapshot.hasData
            ? _listWidget(ctx, snapshot)
            : Text('No Data');
      },
    );
    // return _FlashcardScreen();
  }


  Widget _listWidget(BuildContext ctx, AsyncSnapshot<List<Preference>> snapshot) {
    return ListView.builder(
      itemCount: snapshot.data.length,
      itemBuilder: (ctx, itemPosition) {
        Preference preference = snapshot.data[itemPosition];
        return Text(preference.key + ': ' + preference.value);
      },
    );
  }
}