import 'package:flutter/material.dart';
import 'package:remem_me/model/collection.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/verse_repository.dart';

import '../l10n.dart';

class VerseEditPage extends StatefulWidget {
  VerseEditPage({this.verse, this.collection});

  final Verse verse;
  final Collection collection;

  @override
  _VerseEditState createState() {
    return _VerseEditState(verse ?? Verse(collectionId: collection.id));
  }
}

class _VerseEditState extends State<VerseEditPage> {
  _VerseEditState(this.verse);

  final Verse verse;
  final _formKey = GlobalKey<FormState>();
  final _referenceKey = GlobalKey<FormFieldState>();
  final _sourceKey = GlobalKey<FormFieldState>();
  final _topicKey = GlobalKey<FormFieldState>();
  final _passageKey = GlobalKey<FormFieldState>();


  @override
  Widget build(BuildContext ctx) {
    return Form(
        key: _formKey,
        child: Scaffold(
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
                            ))))));
  }

  Widget _referenceField(BuildContext ctx) {
    return TextFormField(
      key: _referenceKey,
      initialValue: verse.reference,
      validator: _validatorNotEmpty,
      decoration: InputDecoration(
        hintText: 'e.g. 1 Joh 4,16',
        labelText: L10ns.of(ctx).translate('fieldReference'),
      ),
    );
  }

  String _validatorNotEmpty(value) {
    if (value.isEmpty) {
      return 'Please enter some text'; // todo: i18n
    }
    return null;
  }


  Widget _sourceField(BuildContext ctx) {
    return TextFormField(
      key: _sourceKey,
      initialValue: verse.source,
      decoration: InputDecoration(
        hintText: 'e.g. LUT',
        labelText: L10ns.of(ctx).translate('fieldSource'),
      ),
    );
  }

  Widget _topicField(BuildContext ctx) {
    return TextFormField(
      key: _topicKey,
      initialValue: verse.topic,
      decoration: InputDecoration(
        hintText: 'e.g. Love',
        labelText: L10ns.of(ctx).translate('fieldTopic'),
      ),
    );
  }

  Widget _passageField(BuildContext ctx) {
    return TextFormField(
      key: _passageKey,
      initialValue: verse.passage,
      validator: _validatorNotEmpty,
      minLines: 2,
      maxLines: null,
      decoration: InputDecoration(
        labelText: L10ns.of(ctx).translate('fieldPassage'),
      ),
    );
  }

  Widget _submitButton(BuildContext ctx) {
    return FlatButton(
      child: Text('Save',
          style: TextStyle(color: Theme
              .of(ctx)
              .accentColor)),
      onPressed: () async {
        if(_formKey.currentState.validate()) {
          final id = await _save();
          Navigator.pop(ctx, id);
        }
      },
    );
  }

  Future<int> _save() async {
    verse.reference = _referenceKey.currentState.value;
    verse.source = _sourceKey.currentState.value;
    verse.topic = _topicKey.currentState.value;
    verse.passage = _passageKey.currentState.value;
    if (verse.id != null) {
      return VerseRepository.instance.update(verse);
    } else {
      return VerseRepository.instance.insert(verse);
    }
  }
}
