import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/models/models.dart';

import '../widgets/form/form.dart';
import 'edit_screen.dart';

class EditAccountScreen extends StatefulWidget {
  final OnSaveCallback<Account> onSave;
  final Account account;

  EditAccountScreen({
    Key key,
    @required this.onSave,
    this.account,
  }) : super(key: key);

  @override
  _EditAccountScreenState createState() => _EditAccountScreenState();
}

class _EditAccountScreenState extends State<EditAccountScreen> {
  static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  static final _spacing = 16.0;

  String _name;
  String _language;
  String _langRef;
  double _reviewFrequency;
  int _reviewLimit;
  int _dailyGoal;
  String _canon;

  Map<String, String> _languageMap;
  Map<double, String> _frequencyMap;
  Map<String, String> _canonMap;

  Map<String, List<String>> _errors = {};


  @override
  void didChangeDependencies() {
    _options(context);
    super.didChangeDependencies();
  }


  @override
  Widget build(BuildContext ctx) {
    final fields = _fields(ctx);
    if(_errors['messages'] != null) {
      fields.insertAll(0, [Text(_errors['messages'].join('\n'),
            style: Theme.of(ctx)
                .textTheme
                .bodyText1
                .copyWith(color: Theme.of(ctx).errorColor)),
        SizedBox(height: _spacing),
      ]);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.account?.name ?? L10n.of(ctx).t8('menu_account')),
        leading: IconButton(
          icon: Icon(Icons.save_rounded),
          onPressed: () async {
            if (_formKey.currentState.validate()) {
              _formKey.currentState.save();
              final result = widget.account != null
                  ? widget.account.copyWith(
                      name: _name,
                      language: _language,
                      langRef: _langRef,
                      reviewFrequency: _reviewFrequency,
                      reviewLimit: _reviewLimit,
                      dailyGoal: _dailyGoal,
                      canon: _canon)
                  : Account(_name,
                      language: _language,
                      langRef: _langRef,
                      reviewFrequency: _reviewFrequency,
                      reviewLimit: _reviewLimit,
                      dailyGoal: _dailyGoal,
                      canon: _canon);
              try {
                await widget.onSave(result);
              } on ValidationException catch (e) {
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
    );
  }


  List<Widget> _fields(BuildContext ctx) {
    return [
      StringInput(
          l10nKey: 'Account.name',
          iconData: Icons.folder_shared_rounded,
          initialValue: widget.account?.name,
          autofocus: widget.account == null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: Validators.compose([
            Validators.error<String>(_errors['name'], _name),
            Validators.required<String>(ctx)
          ]),
          onSaved: (value) => _name = value),
      SizedBox(height: _spacing),
      DropdownInput<String>(
          l10nKey: 'Account.language',
          iconData: Icons.language_rounded,
          items: _languageMap,
          initialValue: widget.account?.language ??
              Localizations.localeOf(ctx).toString(),
          // eg. 'en_US'
          validator: Validators.compose([
            Validators.error<String>(_errors['language'], _language),
            Validators.required<String>(ctx)
          ]),
          onSaved: (value) => _language = value),
      SizedBox(height: _spacing),
      DropdownInput<String>(
          l10nKey: 'Account.lang_ref',
          iconData: Icons.language_rounded,
          items: _languageMap,
          initialValue: widget.account?.langRef,
          validator: Validators.error<String>(_errors['_langRef'], _langRef),
          onSaved: (value) => _langRef = value),
      SizedBox(height: _spacing),
      DropdownInput<double>(
          l10nKey: 'review_base',
          l10nKeySummary: 'review_base_summary',
          iconData: Icons.date_range_rounded,
          items: _frequencyMap,
          initialValue: widget.account?.reviewFrequency ?? 2.0,
          validator: Validators.compose([
            Validators.error<double>(_errors['reviewFrequency'], _reviewFrequency),
            Validators.required<double>(ctx)
          ]),
          onSaved: (value) => _reviewFrequency = value),
      SizedBox(height: _spacing),
      IntegerInput(
          l10nKey: 'review_limit',
          l10nKeySummary: 'review_limit_summary',
          iconData: Icons.event,
          initialValue: widget.account?.reviewLimit,
          validator: Validators.error<int>(_errors['reviewLimit'], _reviewLimit),
          onSaved: (value) => _reviewLimit = value),
      SizedBox(height: _spacing),
      IntegerInput(
          l10nKey: 'daily_goal',
          iconData: Icons.flag,
          initialValue: widget.account?.dailyGoal,
          validator: Validators.error<int>(_errors['dailyGoal'], _dailyGoal),
          onSaved: (value) => _dailyGoal = value),
      SizedBox(height: _spacing),
      DropdownInput<String>(
          l10nKey: 'Account.canon',
          iconData: Icons.sort,
          items: _canonMap,
          initialValue: widget.account?.canon ?? 'lut',
          validator: Validators.compose([
            Validators.error<String>(_errors['canon'], _canon),
            Validators.required<String>(ctx)
          ]),
          onSaved: (value) => _canon = value),
    ];
  }


  void _options(BuildContext ctx) {
    _languageMap = {
      //Localizations.localeOf(context).toString():
      //LocaleNames.of(context).nameOf(Localizations.localeOf(context).toString()),
      'de': LocaleNames.of(ctx).nameOf('de'),
      'en': LocaleNames.of(ctx).nameOf('en'),
      'es': LocaleNames.of(ctx).nameOf('es'),
      'fr': LocaleNames.of(ctx).nameOf('fr'),
    };
    _languageMap.putIfAbsent(
        Localizations.localeOf(ctx).toString(),
        () => LocaleNames.of(ctx)
            .nameOf(Localizations.localeOf(ctx).toString()));
    if (widget.account?.language != null) {
      _languageMap.putIfAbsent(
          widget.account.language,
          () => LocaleNames.of(ctx)
              .nameOf(Localizations.localeOf(ctx).toString()));
    }
    if (widget.account?.langRef != null) {
      _languageMap.putIfAbsent(
          widget.account.langRef,
          () => LocaleNames.of(ctx)
              .nameOf(Localizations.localeOf(ctx).toString()));
    }
    _frequencyMap = {
      1.25: L10n.of(ctx).t8('Frequency.veryOften'),
      1.5: L10n.of(ctx).t8('Frequency.often'),
      2.0: L10n.of(ctx).t8('Frequency.normally'),
      2.5: L10n.of(ctx).t8('Frequency.rarely'),
      3.0: L10n.of(ctx).t8('Frequency.veryRarely')
    };

    _canonMap = {
      'lut': L10n.of(ctx).t8('Canon.lut'),
    };
  }

}
