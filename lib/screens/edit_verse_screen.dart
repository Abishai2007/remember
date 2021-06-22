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
import 'package:repository_hive/repository_hive.dart';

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
  String _image;

  Map<String, List<String>> _errors = {};

  BibleQuery _query;
  Account _currentAccount;
  var _includeNumbers = false;

  @override
  void initState() {
    super.initState();
    _currentAccount =
        (BlocProvider.of<AccountsBloc>(context).state as AccountsLoadSuccess)
            .currentAccount;
    Settings().loadBool(Settings.INCLUDE_NUMBERS).then(
        (value) => setState(() => _includeNumbers = value ?? _includeNumbers));
    BibleQueryService()
        .init(_currentAccount.language)
        .then((_) => _createQuery());
  }

  @override
  Widget build(BuildContext ctx) {
    final fields = _fields(ctx);
    fields.insertAll(0, _errorMessages(ctx));
    return Scaffold(
      appBar: AppBar(
        title: _query == null
            ? Text(widget.verse?.reference ?? L10n.of(ctx).t8('new_verses'))
            : null,
        leading: IconButton(
          icon: Icon(Icons.save_rounded),
          onPressed: _saveForm,
        ),
        actions: _query != null
            ? [
                Icon(Icons.format_list_numbered_rounded),
                Switch(
                    value: _includeNumbers,
                    onChanged: (value) async {
                      await Settings()
                          .saveBool(Settings.INCLUDE_NUMBERS, value);
                      setState(() => _includeNumbers = value);
                    }),
                SizedBox(
                  width: 96,
                )
              ]
            : [],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: fields,
          ),
          onChanged: _createQuery,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      floatingActionButton: _query != null
          ? FloatingActionButton(
              onPressed: _retrievePassage,
              child: Icon(Icons.menu_book_rounded),
            )
          : null,
    );
  }

  void _retrievePassage() async {
    final result = await showDialog<String>(
        context: context,
        builder: (BuildContext context) {
          return BibleWeb(_query);
        });
    if (result != null) _passageKey.currentState.didChange(result);
  }

  List<Widget> _errorMessages(BuildContext ctx) {
    return _errors['messages'] != null
        ? [
            Text(_errors['messages'].join('\n'),
                style: Theme.of(ctx)
                    .textTheme
                    .bodyText1
                    .copyWith(color: Theme.of(ctx).errorColor)),
            SizedBox(height: _spacing),
          ]
        : [];
  }

  void _saveForm() async {
    if (_formKey.currentState.validate()) {
      _formKey.currentState.save();
      final result = widget.verse != null ? _updatedVerse() : _createdVerse();
      try {
        await widget.onSave(result);
      } on MessageException catch (e) {
        setState(() {
          _errors = e.messages;
        });
      }
      // Navigator.pop(ctx, result);
    }
  }

  Verse _updatedVerse() {
    return widget.verse.copyWith(
      reference: _reference,
      passage: _passage,
      topic: _topic,
      source: _source,
      image: _image,
    );
  }

  Verse _createdVerse() {
    return Verse(_reference, _passage,
        topic: _topic,
        source: _source,
        image: _image,
        account: _currentAccount.id);
  }

  List<Widget> _fields(BuildContext ctx) {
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
            width: 128,
            child: StringInput(
                fieldKey: _sourceKey,
                l10nKey: 'source',
                initialValue: widget.verse?.source,
                optionBuilder: _sourceOptionBuilder,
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
      SizedBox(height: _spacing),
      StringInput(
          l10nKey: 'Verse.image',
          initialValue: widget.verse?.image,
          validator: Validators.url(ctx),
          onSaved: (value) => _image = value),
    ];
  }

  void _createQuery() {
    if (_referenceKey.currentState.value != null &&
        _sourceKey.currentState.value != null) {
      setState(() {
        _query = BibleQueryService().bibleQuery(_sourceKey.currentState.value,
            _referenceKey.currentState.value, _currentAccount.books);
      });
    }
  }

  OptionBuilder _sourceOptionBuilder = (BuildContext context) {
    if (BibleQueryService().versions != null) {
      return BibleQueryService()
          .versions
          .entries
          .map((entry) => PopupMenuItem<String>(
                value: entry.key,
                child: Text(entry.value.name),
              ))
          .toList();
    } else {
      return [];
    }
  };
}
