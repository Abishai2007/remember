import 'package:flutter/material.dart';
import 'package:remem_me/model/collection.dart';
import 'package:remem_me/repository/collection_repository.dart';
import 'package:remem_me/util/validators.dart';

import '../l10n.dart';

class CollectionEditPage extends StatefulWidget {
  CollectionEditPage({this.collection});

  final Collection collection;

  @override
  _CollectionEditState createState() {
    return _CollectionEditState(collection ?? Collection());
  }
}

class _CollectionEditState extends State<CollectionEditPage> {
  _CollectionEditState(this.collection) {
    _fields.forEach((field) => _fieldKeys[field] = GlobalKey<FormFieldState>());
  }

  final Collection collection;
  final _formKey = GlobalKey<FormState>();
  final _fields = ['title', 'label', 'description', 'website', 'languageRef', 'languagePsg', 'isPublic'];
  final _fieldKeys = Map<String, GlobalKey<FormFieldState>>();


  @override
  Widget build(BuildContext ctx) {
    return Form(
        key: _formKey,
        child: Scaffold(
            appBar: AppBar(
              title: Text("Edit Collection"), // todo: i18n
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
                                  _textField(ctx, 'title', collection.title, validatorNotEmpty),
                                  _textField(ctx, 'label', collection.label, null),
                                  _textField(ctx, 'description', collection.description, null),
                                  _textField(ctx, 'website', collection.website, null),
                                  _textField(ctx, 'languageRef', collection.languageRef, validatorNotEmpty),
                                  _textField(ctx, 'languagePsg', collection.languagePsg, validatorNotEmpty),
                                  // _textField(ctx, 'isPublic', collection.isPublic, null),
                                ],
                              ),
                            ))))));
  }

  Widget _textField(BuildContext ctx, String field, String initialValue, Function(String) validator) {
    return TextFormField(
      key: _fieldKeys[field],
      initialValue: initialValue,
      validator: validator,
      decoration: InputDecoration(
        labelText: L10ns.of(ctx).translate('Collection_' + field),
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
    collection.title = _fieldKeys['title'].currentState.value;
    collection.label = _fieldKeys['label'].currentState.value;
    collection.description = _fieldKeys['description'].currentState.value;
    collection.website = _fieldKeys['website'].currentState.value;
    collection.languageRef = _fieldKeys['languageRef'].currentState.value;
    collection.languagePsg = _fieldKeys['languagePsg'].currentState.value;
    // collection.isPublic = _fieldKeys['isPublic'].currentState.value;

    if (collection.id != null) {
      return CollectionRepository.instance.update(collection);
    } else {
      return CollectionRepository.instance.insert(collection);
    }
  }
}
