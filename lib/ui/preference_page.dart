import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/ui/empty.dart';
import 'package:remem_me/util/theme.dart';

import '../l10n.dart';
import 'loading.dart';

class PreferencePage extends StatelessWidget {
  PreferenceBloc _bloc(BuildContext ctx) {
    return BlocProvider.of<PreferenceBloc>(ctx);
  }


  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
        appBar: AppBar(
          title: Text(L10ns.of(ctx).translate('menu_settings')),
          backgroundColor: RememMeTheme.appColor,
        ),
        body: Container(
            margin: EdgeInsets.all(16.0),
            child: _content(ctx))
    );
  }

  Widget _content(BuildContext ctx) {
    return StreamBuilder(
      stream: _bloc(ctx).listAll$,
      builder: (BuildContext ctx, AsyncSnapshot<List<Preference>> snapshot) {
        return snapshot.hasData
            ? snapshot.data.length > 0 ? _listWidget(ctx, snapshot) : Empty()
            : Loading();
      },
    );
  }

  Widget _listWidget(BuildContext ctx,
      AsyncSnapshot<List<Preference>> snapshot) {
    return ListView.builder(
      itemCount: snapshot.data.length,
      itemBuilder: (ctx, itemPosition) {
        Preference preference = snapshot.data[itemPosition];
        return _preferenceField(ctx, preference);
      },
    );
  }

  Widget _preferenceField(BuildContext ctx, Preference preference) {
    final txt = TextEditingController(text: preference.value);
    return TextField(
          controller: txt,
          onChanged: (String text) async {
            await _bloc(ctx).updateValue(preference, text);
            _bloc(ctx).fetchPreferences();
            },
          decoration: InputDecoration(
            hintText: L10ns.of(ctx).translate('${preference.key}_description'),
            labelText: L10ns.of(ctx).translate('${preference.key}_title'),
          ),
        );
  }

}


