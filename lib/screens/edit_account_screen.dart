import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localized_locales/flutter_localized_locales.dart';
import 'package:remem_me/models/models.dart';

import '../l10n.dart';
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

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.account?.name ?? L10ns.of(ctx).t8('menu_account')),
        leading: IconButton(
          icon: Icon(Icons.save_rounded),
          onPressed: () {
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
              widget.onSave(result);
              Navigator.pop(ctx, result);
            }
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              StringInput(
                  l10nKey: 'account_name',
                  iconData: Icons.folder_shared_rounded,
                  initialValue: widget.account?.name,
                  autofocus: widget.account == null,
                  validator: (val) => val.trim().isEmpty
                      ? L10ns.of(ctx).t8('edit_error')
                      : null,
                  onSaved: (value) => _name = value),
              SizedBox(height: _spacing),
              DropdownInput<String>(
                  l10nKey: 'account_language',
                  iconData: Icons.language_rounded,
                  items: languageMap(ctx),
                  initialValue: widget.account?.language ??
                      Localizations.localeOf(ctx).toString(),
                  // eg. 'en_US'
                  onSaved: (value) => _language = value),
              SizedBox(height: _spacing),
              DropdownInput<String>(
                  l10nKey: 'account_lang_ref',
                  iconData: Icons.language_rounded,
                  items: languageMap(ctx),
                  initialValue: widget.account?.langRef,
                  onSaved: (value) => _langRef = value),
              SizedBox(height: _spacing),
              DropdownInput<double>(
                  l10nKey: 'review_base',
                  l10nKeySummary: 'review_base_summary',
                  iconData: Icons.date_range_rounded,
                  items: frequencyMap(ctx),
                  initialValue: widget.account?.reviewFrequency,
                  onSaved: (value) => _reviewFrequency = value),
              SizedBox(height: _spacing),
              IntegerInput(
                  l10nKey: 'review_limit',
                  l10nKeySummary: 'review_limit_summary',
                  iconData: Icons.event,
                  initialValue: widget.account?.reviewLimit,
                  onSaved: (value) => _reviewLimit = value),
              SizedBox(height: _spacing),
              IntegerInput(
                  l10nKey: 'daily_goal',
                  iconData: Icons.flag,
                  initialValue: widget.account?.dailyGoal,
                  onSaved: (value) => _dailyGoal = value),
              SizedBox(height: _spacing),
              DropdownInput<String>(
                  l10nKey: 'account_canon',
                  iconData: Icons.sort,
                  items: canonMap(ctx),
                  initialValue: widget.account?.canon,
                  onSaved: (value) => _canon = value),
            ],
          ),
        ),
      ),
    );
  }

  languageMap(BuildContext ctx) {
    return {
      Localizations.localeOf(ctx).toString():
          LocaleNames.of(ctx).nameOf(Localizations.localeOf(ctx).toString()),
      'de': LocaleNames.of(ctx).nameOf('de'),
      'en': LocaleNames.of(ctx).nameOf('en'),
      'es': LocaleNames.of(ctx).nameOf('es'),
      'fr': LocaleNames.of(ctx).nameOf('fr'),
    };
  }

  frequencyMap(BuildContext ctx) {
    return {
      1.25: L10ns.of(ctx).t8('Frequency.veryOften'),
      1.5: L10ns.of(ctx).t8('Frequency.often'),
      2.0: L10ns.of(ctx).t8('Frequency.normally'),
      2.5: L10ns.of(ctx).t8('Frequency.rarely'),
      3.0: L10ns.of(ctx).t8('Frequency.veryRarely')
    };
  }

  canonMap(BuildContext ctx) {
    return {
      'lut': L10ns.of(ctx).t8('Canon.lut'),
    };
  }
}
