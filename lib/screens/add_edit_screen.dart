import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:verses_app_core/verses_app_core.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

import '../l10n.dart';

typedef OnSaveCallback = Function(String reference, String passage);

class AddEditScreen extends StatefulWidget {
  final bool isEditing;
  final OnSaveCallback onSave;
  final Verse verse;

  AddEditScreen({
    Key key,
    @required this.onSave,
    @required this.isEditing,
    this.verse,
  }) : super(key: key ?? ArchSampleKeys.addVerseScreen);

  @override
  _AddEditScreenState createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _reference;
  String _passage;

  bool get isEditing => widget.isEditing;

  @override
  Widget build(BuildContext context) {
    final localizations = L10ns.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? L10ns.of(context).t8('edit_verse') : L10ns.of(context).t8('menu_add'),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: isEditing ? widget.verse.reference : '',
                key: ArchSampleKeys.referenceField,
                autofocus: !isEditing,
                style: textTheme.headline5,
                decoration: InputDecoration(
                  hintText: L10ns.of(context).t8('new_verses'),
                ),
                validator: (val) {
                  return val.trim().isEmpty
                      ? L10ns.of(context).t8('edit_error')
                      : null;
                },
                onSaved: (value) => _reference = value,
              ),
              TextFormField(
                initialValue: isEditing ? widget.verse.passage : '',
                key: ArchSampleKeys.passageField,
                maxLines: 10,
                style: textTheme.subtitle1,
                decoration: InputDecoration(
                  hintText: L10ns.of(context).t8('passage'),
                ),
                onSaved: (value) => _passage = value,
              )
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        key:
            isEditing ? ArchSampleKeys.saveVerseFab : ArchSampleKeys.saveNewVerse,
        tooltip: isEditing ? L10ns.of(context).t8('edit_verse') : L10ns.of(context).t8('menu_add'),
        child: Icon(isEditing ? Icons.check : Icons.add),
        onPressed: () {
          if (_formKey.currentState.validate()) {
            _formKey.currentState.save();
            widget.onSave(_reference, _passage);
            Navigator.pop(context);
          }
        },
      ),
    );
  }
}
