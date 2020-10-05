import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:verses_app_core/verses_app_core.dart';
import 'package:verses_repository_core/verses_repository_core.dart';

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
    final localizations = ArchSampleLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? localizations.editVerse : localizations.addVerse,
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
                  hintText: localizations.newVerseHint,
                ),
                validator: (val) {
                  return val.trim().isEmpty
                      ? localizations.emptyVerseError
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
                  hintText: localizations.passagesHint,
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
        tooltip: isEditing ? localizations.saveChanges : localizations.addVerse,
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
