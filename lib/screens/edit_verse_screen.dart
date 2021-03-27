import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/models/models.dart';

import 'edit_screen.dart';

class EditVerseScreen extends StatefulWidget {
  final OnSaveCallback<Verse> onSave;
  final Verse verse;

  EditVerseScreen({
    Key key,
    @required this.onSave,
    this.verse,
  }) : super(key: key);

  @override
  _EditVerseScreenState createState() => _EditVerseScreenState();
}

class _EditVerseScreenState extends State<EditVerseScreen> {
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
          icon: Icon(Icons.save_rounded),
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
                autofocus: widget.verse == null,
                style: textTheme.headline5,
                decoration: InputDecoration(
                  hintText: L10n.of(ctx).t8('new_verses'),
                ),
                validator: (val) {
                  return val.trim().isEmpty
                      ? L10n.of(ctx).t8('edit_error')
                      : null;
                },
                onSaved: (value) => _reference = value,
              ),
              TextFormField(
                initialValue: widget.verse?.topic ?? '',
                style: textTheme.subtitle1,
                decoration: InputDecoration(
                  hintText: L10n.of(ctx).t8('topic'),
                ),
                onSaved: (value) => _topic = value,
              ),
              TextFormField(
                initialValue: widget.verse?.source ?? '',
                style: textTheme.subtitle1,
                decoration: InputDecoration(
                  hintText: L10n.of(ctx).t8('source'),
                ),
                onSaved: (value) => _source = value,
              ),
              TextFormField(
                initialValue: widget.verse?.passage ?? '',
                maxLines: 20,
                style: textTheme.subtitle1,
                decoration: InputDecoration(
                  hintText: L10n.of(ctx).t8('passage'),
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
        child: Icon(Icons.save_rounded, color: Colors.white,),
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
