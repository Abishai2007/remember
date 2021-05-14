import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/models/bibles/bibles.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/bible_query_service.dart';
import 'package:remem_me/widgets/bible/bible.dart';
import 'package:remem_me/widgets/form/form.dart';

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
  static final _formKey = GlobalKey<FormState>();
  static final _referenceKey = GlobalKey<FormFieldState>();
  static final _sourceKey = GlobalKey<FormFieldState>();
  static final _passageKey = GlobalKey<FormFieldState>();
  static final _spacing = 16.0;

  String _reference;
  String _passage;
  String _topic;
  String _source;

  Map<String, List<String>> _errors = {};

  BibleQuery query;

  @override
  Widget build(BuildContext ctx) {
    final currentAccount =
        (BlocProvider.of<AccountsBloc>(ctx).state as AccountsLoadSuccess)
            .currentAccount;
    BibleQueryService().loadPatterns(currentAccount.referenceLanguage());
    final fields = _fields(ctx, currentAccount);
    if (_errors['messages'] != null) {
      fields.insertAll(0, [
        Text(_errors['messages'].join('\n'),
            style: Theme.of(ctx)
                .textTheme
                .bodyText1
                .copyWith(color: Theme.of(ctx).errorColor)),
        SizedBox(height: _spacing),
      ]);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.verse?.reference ?? L10n.of(ctx).t8('new_verses')),
        leading: IconButton(
          icon: Icon(Icons.save_rounded),
          onPressed: () async {
            if (_formKey.currentState.validate()) {
              _formKey.currentState.save();
              final result = widget.verse != null
                  ? updatedVerse()
                  : createdVerse(currentAccount);
              try {
                await widget.onSave(result);
              } on RepositoryException catch (e) {
                setState(() {
                  _errors = e.messages;
                });
              }
              // Navigator.pop(ctx, result);
            }
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: fields,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      floatingActionButton: query != null
          ? FloatingActionButton(
              onPressed: () async {
                final result = await showDialog<String>(
                    context: context,
                    builder: (BuildContext context) {
                      return BibleWeb(query);
                    });
                _passageKey.currentState.didChange(result);
              },
              child: Icon(Icons.menu_book_rounded),
            )
          : null,
    );
  }

  Verse updatedVerse() {
    return widget.verse.copyWith(
        reference: _reference,
        passage: _passage,
        topic: _topic,
        source: _source);
  }

  Verse createdVerse(Account account) {
    return Verse(_reference, _passage,
        topic: _topic, source: _source, account: account.id);
  }

  List<Widget> _fields(BuildContext ctx, Account account) {
    return [
      StringInput(
          fieldKey: _referenceKey,
          l10nKey: 'reference',
          initialValue: widget.verse?.reference,
          autofocus: widget.verse == null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: Validators.compose([
            Validators.error<String>(_errors['reference'], _reference),
            Validators.required<String>(ctx)
          ]),
          onChanged: (value) {
            if (_sourceKey.currentState.value != null) {
              _createQuery(account);
            }
          },
          onSaved: (value) => _reference = value),
      SizedBox(height: _spacing),
      Row(children: [
        Expanded(
            child: StringInput(
                l10nKey: 'topic',
                initialValue: widget.verse?.topic,
                onSaved: (value) => _topic = value)),
        SizedBox(width: _spacing),
        SizedBox(
            width: 96,
            child: StringInput(
                fieldKey: _sourceKey,
                l10nKey: 'source',
                initialValue: widget.verse?.source,
                onChanged: (value) {
                  if (_referenceKey.currentState.value != null) {
                    _createQuery(account);
                  }
                },
                onSaved: (value) => _source = value)),
      ]),
      SizedBox(height: _spacing),
      StringInput(
          fieldKey: _passageKey,
          maxLines: 20,
          l10nKey: 'passage',
          initialValue: widget.verse?.passage,
          validator: Validators.required<String>(ctx),
          onSaved: (value) => _passage = value),
    ];
  }

  void _createQuery(Account account) {
    setState(() {
      query = BibleQueryService().bibleQuery(_sourceKey.currentState.value,
          _referenceKey.currentState.value, account.books);
    });
  }
}
