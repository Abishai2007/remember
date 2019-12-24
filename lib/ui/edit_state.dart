import 'package:flutter/material.dart';
import 'package:moor/moor.dart' as moor;

import '../l10n.dart';

/// State to keep track of changes to the form fields
abstract class EditState<T extends StatefulWidget> extends State<T> {
  EditState({this.entityName, this.propertyNames, this.action}) {
    propertyNames.forEach((field) => _fieldKeys[field] = GlobalKey<FormFieldState>());
  }

  final String entityName;
  final List<String> propertyNames;
  final String action;

  final _formKey = GlobalKey<FormState>();
  final _fieldKeys = Map<String, GlobalKey<FormFieldState>>();


  @override
  Widget build(BuildContext ctx) {
    return Form(
        key: _formKey,
        child: Scaffold(
            appBar: AppBar(
              title: Text(L10ns.of(ctx).translate('${entityName}_$action')),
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
                                children: fields(ctx),
                              ),
                            ))))));
  }

  Widget textField(BuildContext ctx, String propertyName, String initialValue, Function(BuildContext, String) validator) {
    return TextFormField(
      key: _fieldKeys[propertyName],
      initialValue: initialValue,
      validator: validator != null ? (String value) => validator(ctx, value) : null,
      decoration: InputDecoration(
        labelText: L10ns.of(ctx).translate('${entityName}_$propertyName'),
        hintText: L10ns.of(ctx).translate('${entityName}_${propertyName}_hint'),
      ),
    );
  }

  Widget textArea(BuildContext ctx, String propertyName, String initialValue, Function(BuildContext, String) validator) {
    return TextFormField(
      key: _fieldKeys[propertyName],
      initialValue: initialValue,
      validator: (String value) => validator(ctx, value),
      minLines: 2,
      maxLines: null,
      decoration: InputDecoration(
        labelText: L10ns.of(ctx).translate('${entityName}_$propertyName'),
        hintText: L10ns.of(ctx).translate('${entityName}_${propertyName}_hint'),
      ),
    );
  }

  moor.Value value(String propertyName) => moor.Value<String>(_fieldKeys[propertyName].currentState.value);

  String validatorNotEmpty(BuildContext ctx, String value) {
    if (value.isEmpty) {
      return L10ns.of(ctx).translate('validatorNotEmpty'); // todo: i18n
    }
    return null;
  }

  Widget _submitButton(BuildContext ctx) {
    return FlatButton(
      child: Text(L10ns.of(ctx).translate('action_save'),
          style: TextStyle(color: Theme
              .of(ctx)
              .accentColor)),
      onPressed: () async {
        if(_formKey.currentState.validate()) {
          final id = await save();
          Navigator.pop(ctx, id);
        }
      },
    );
  }

  List<Widget> fields(BuildContext ctx);

  Future<bool> save();
}
