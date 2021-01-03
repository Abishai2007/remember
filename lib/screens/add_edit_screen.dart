import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/models/models.dart';
import 'package:verses_app_core/verses_app_core.dart';

import '../l10n.dart';

typedef OnSaveCallback = Function(Verse verse);

class AddEditScreen extends StatefulWidget {
  final OnSaveCallback onSave;
  final Verse verse;

  AddEditScreen({
    Key key,
    @required this.onSave,
    this.verse,
  }) : super(key: key ?? ArchSampleKeys.addVerseScreen);

  @override
  _AddEditScreenState createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _reference;
  String _passage;
  String _topic;
  String _source;

  @override
  Widget build(BuildContext ctx) {
    final textTheme = Theme.of(ctx).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.save),
          onPressed: () {
          if (_formKey.currentState.validate()) {
            _formKey.currentState.save();
            final result = widget.verse != null
                ? widget.verse
                .copyWith(reference: _reference, passage: _passage, topic: _topic, source: _source)
                : Verse(_reference, _passage, topic: _topic, source: _source,
                account: (BlocProvider.of<AccountsBloc>(ctx).state
                as AccountsLoadSuccess)
                    .currentAccount
                    .id);
            widget.onSave(result);
            Navigator.pop(ctx, result);
          }
        },),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: widget.verse?.reference ?? '',
                key: ArchSampleKeys.referenceField,
                autofocus: widget.verse == null,
                style: textTheme.headline5,
                decoration: InputDecoration(
                  hintText: L10ns.of(ctx).t8('new_verses'),
                ),
                validator: (val) {
                  return val.trim().isEmpty
                      ? L10ns.of(ctx).t8('edit_error')
                      : null;
                },
                onSaved: (value) => _reference = value,
              ),
              TextFormField(
                initialValue: widget.verse?.topic ?? '',
                key: ArchSampleKeys.topicField,
                style: textTheme.subtitle1,
                decoration: InputDecoration(
                  hintText: L10ns.of(ctx).t8('topic'),
                ),
                onSaved: (value) => _topic = value,
              ),
              TextFormField(
                initialValue: widget.verse?.source ?? '',
                key: ArchSampleKeys.sourceField,
                style: textTheme.subtitle1,
                decoration: InputDecoration(
                  hintText: L10ns.of(ctx).t8('source'),
                ),
                onSaved: (value) => _source = value,
              ),
              TextFormField(
                initialValue: widget.verse?.passage ?? '',
                key: ArchSampleKeys.passageField,
                maxLines: 20,
                style: textTheme.subtitle1,
                decoration: InputDecoration(
                  hintText: L10ns.of(ctx).t8('passage'),
                ),
                onSaved: (value) => _passage = value,
              )
            ],
          ),
        ),
      ),
/*      floatingActionButton: FloatingActionButton(
        key: ArchSampleKeys.saveVerseFab,
        tooltip: L10ns.of(ctx).t8('edit_verse'),
        backgroundColor: Theme.of(ctx).primaryColor,
        child: Icon(Icons.save, color: Colors.white,),
        onPressed: () {
          if (_formKey.currentState.validate()) {
            _formKey.currentState.save();
            final result = widget.verse != null
                ? widget.verse
                .copyWith(reference: _reference, passage: _passage, topic: _topic, source: _source)
                : Verse(_reference, _passage, topic: _topic, source: _source,
                account: (BlocProvider.of<AccountsBloc>(ctx).state
                as AccountsLoadSuccess)
                    .currentAccount
                    .id);
            Navigator.pop(ctx, result);
          }
        },
      ),*/
    );
  }
}
