import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/verse_edit_bloc.dart';
import 'package:remem_me/model/verse.dart';

import '../l10n.dart';

class VerseEditPage extends StatelessWidget {
  VerseEditPage({this.verse});

  final Verse verse;

  @override
  Widget build(BuildContext ctx) {
    return BlocProvider(
        bloc: VerseEditBloc(), child: _VerseEditScreen(verse: verse));
  }
}

class _VerseEditScreen extends StatelessWidget {
  _VerseEditScreen({this.verse});

  final Verse verse;

  VerseEditBloc _bloc(BuildContext ctx) {
    return BlocProvider.of<VerseEditBloc>(ctx);
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Second Route"), // todo: i18n
          backgroundColor: Colors.transparent,
          actions: <Widget>[_submitButton(ctx)],
        ),
        body: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints viewport) =>
                Scrollbar(
                    child: SingleChildScrollView(
                        child: Container(
                  padding: EdgeInsets.all(16.0),
                  constraints: BoxConstraints(
                    minHeight: viewport.maxHeight,
                  ),
                  child: Column(
                    children: <Widget>[
                      _referenceField(ctx),
                      _sourceField(ctx),
                      _topicField(ctx),
                      _passageField(ctx),
                    ],
                  ),
                )))));

/*        Container(
            margin: EdgeInsets.all(16.0),
            child: Column(
              children: <Widget>[
                _referenceField(ctx),
                _sourceField(ctx),
                _topicField(ctx),
                _passageField(ctx),
              ],
            )));*/
  }

  Widget _referenceField(BuildContext ctx) {
    final txt = TextEditingController(text: verse?.reference);
    _bloc(ctx).onReferenceChanged(verse?.reference);
    return StreamBuilder(
      stream: _bloc(ctx).reference$,
      builder: (ctx, snapshot) {
        return TextField(
          controller: txt,
          onChanged: _bloc(ctx).onReferenceChanged,
          decoration: InputDecoration(
            hintText: 'e.g. 1 Joh 4,16',
            labelText: L10ns.of(ctx).translate('fieldReference'),
            errorText: snapshot.error,
          ),
        );
      },
    );
  }

  Widget _sourceField(BuildContext ctx) {
    final txt = TextEditingController(text: verse?.source);
    _bloc(ctx).onSourceChanged(verse?.source);
    return StreamBuilder(
      stream: _bloc(ctx).source$,
      builder: (ctx, snapshot) {
        return TextField(
          controller: txt,
          onChanged: _bloc(ctx).onSourceChanged,
          decoration: InputDecoration(
            hintText: 'e.g. LUT',
            labelText: L10ns.of(ctx).translate('fieldSource'),
            errorText: snapshot.error,
          ),
        );
      },
    );
  }

  Widget _topicField(BuildContext ctx) {
    final txt = TextEditingController(text: verse?.topic);
    _bloc(ctx).onTopicChanged(verse?.topic);
    return StreamBuilder(
      stream: _bloc(ctx).topic$,
      builder: (ctx, snapshot) {
        return TextField(
          controller: txt,
          onChanged: _bloc(ctx).onTopicChanged,
          decoration: InputDecoration(
            hintText: 'e.g. Love',
            labelText: L10ns.of(ctx).translate('fieldTopic'),
            errorText: snapshot.error,
          ),
        );
      },
    );
  }

  Widget _passageField(BuildContext ctx) {
    final txt = TextEditingController(text: verse?.passage);
    _bloc(ctx).onPassageChanged(verse?.passage);
    return StreamBuilder(
      stream: _bloc(ctx).passage$,
      builder: (ctx, snapshot) {
        return TextField(
          minLines: 2,
          maxLines: null,
          controller: txt,
          onChanged: _bloc(ctx).onPassageChanged,
          decoration: InputDecoration(
            labelText: L10ns.of(ctx).translate('fieldPassage'),
            errorText: snapshot.error,
          ),
        );
      },
    );
  }

  Widget _submitButton(BuildContext ctx) {
    return StreamBuilder(
        stream: _bloc(ctx).validVerse$,
        builder: (ctx, snapshot) {
          return FlatButton(
            child: Text('Save', style: TextStyle(color: Theme.of(ctx).accentColor)),
            onPressed: () async {
              final id = await _bloc(ctx).save(snapshot.data);
              Navigator.pop(ctx, id);
            },
          );
        });
  }
}
