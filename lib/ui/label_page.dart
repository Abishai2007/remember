import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/label_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/model/label.dart';
import 'package:remem_me/ui/empty.dart';
import 'package:remem_me/util/theme.dart';

import '../l10n.dart';
import 'label_edit_dialog.dart';
import 'loading.dart';

/// Navigation endpoint for label management
/// Creates a LabelScreen
/// Provides a bloc that can be injected to the LabelScreen
class LabelPage extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocProvider(
      bloc: LabelBloc(BlocProvider.of<PreferenceBloc>(ctx)),
      child: _LabelScreen(),
    );
  }
}

/// Screen for viewing and managing a list of labels
class _LabelScreen extends StatelessWidget {
  LabelBloc _bloc(BuildContext ctx) {
    return BlocProvider.of<LabelBloc>(ctx);
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(
        title: Text(L10ns.of(ctx).translate('menu_labels')),
        backgroundColor: RememMeTheme.appColor,
      ),
      body: Container(margin: EdgeInsets.all(16.0), child: _content(ctx)),
      floatingActionButton: _addButton(ctx),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _content(BuildContext ctx) {
    return StreamBuilder(
      stream: _bloc(ctx).list$,
      builder: (BuildContext ctx, AsyncSnapshot<List<Label>> snapshot) {
        return snapshot.hasData ? _listWidget(ctx, snapshot.data) : Loading();
      },
    );
  }

  Widget _listWidget(BuildContext ctx, List<Label> labels) {
    return labels.length > 0
        ? ListView.builder(
      itemCount: labels.length,
      itemBuilder: (ctx, itemPosition) {
        Label label = labels[itemPosition];
        return _labelItem(ctx, label);
      },
    )
        : Empty();
  }

  Widget _labelItem(BuildContext ctx, Label label) {
    return ListTile(
      leading: IconButton(
        icon: Icon(Icons.edit),
        onPressed: () async {
          final labelId = await showDialog<int>(
              context: ctx,
              builder: (BuildContext context) =>
                  LabelEditDialog(label));
          print('Label saved with id $labelId');
          if (labelId != null) {
            _bloc(ctx).fetchLabels();
          }
        },
      ),
      title: Text(label.text),
      trailing: IconButton(
        icon: Icon(Icons.delete),
        onPressed: () => {},
      ),
    );
  }

  Widget _addButton(BuildContext ctx) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.0),
      child: FloatingActionButton(
        elevation: 5.0,
        onPressed: () async {
          final prefs = BlocProvider.of<PreferenceBloc>(ctx);
          final collectionId = prefs.getInt('prefCurrentCollection');
          final labelId = await showDialog<int>(
              context: ctx,
              builder: (BuildContext context) =>
                  LabelEditDialog(Label(collectionId: collectionId)));
          print('Label saved with id $labelId');
          if (labelId != null) {
            _bloc(ctx).fetchLabels();
          }
        },
        backgroundColor: Theme
            .of(ctx)
            .primaryColor,
        child: Icon(
          Icons.add,
          size: 32.0,
          color: Colors.white,
        ),
      ),
    );
  }
}
