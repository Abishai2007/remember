import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remem_me/models/models.dart';

import '../l10n.dart';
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
        title: Text(L10ns.of(ctx).t8('menu_account')),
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
              field(ctx,
                  l10nKey: 'account_name',
                  initialValue: widget.account?.name,
                  autofocus: widget.account == null,
                  validator: (val) => val.trim().isEmpty
                      ? L10ns.of(ctx).t8('edit_error')
                      : null,
                  onSaved: (value) => _name = value),
              field(ctx,
                  l10nKey: 'account_language',
                  initialValue: widget.account?.language ??
                      Localizations.localeOf(context).toString(), // eg. 'en_US'
                  onSaved: (value) => _language = value),
              field(ctx,
                  l10nKey: 'account_lang_ref',
                  initialValue: widget.account?.langRef,
                  onSaved: (value) =>
                      _langRef = value.isNotEmpty ? value : null),
              field(ctx,
                  inputType: InputType.DECIMAL,
                  l10nKey: 'review_base',
                  l10nKeySummary: 'review_base_summary',
                  initialValue: widget.account?.reviewFrequency?.toString(),
                  onSaved: (value) => _reviewFrequency = double.parse(value)),
              field(ctx,
                  inputType: InputType.INTEGER,
                  l10nKey: 'review_limit',
                  l10nKeySummary: 'review_limit_summary',
                  initialValue: widget.account?.reviewLimit.toString(),
                  onSaved: (value) =>
                      _reviewLimit = value.isNotEmpty ? int.parse(value) : 0),
              field(ctx,
                  inputType: InputType.INTEGER,
                  l10nKey: 'daily_goal',
                  initialValue: widget.account?.dailyGoal.toString(),
                  onSaved: (value) =>
                      _dailyGoal = value.isNotEmpty ? int.parse(value) : 0),
              field(ctx,
                  l10nKey: 'account_canon',
                  initialValue: widget.account?.canon,
                  onSaved: (value) => _canon = value),
            ],
          ),
        ),
      ),
    );
  }

  Row field(BuildContext ctx,
      {InputType inputType = InputType.TEXT,
      String l10nKey,
      String l10nKeySummary,
      String initialValue,
      bool autofocus,
      String Function(String) validator,
      void Function(String) onSaved}) {
    return Row(
      children: [
        Expanded(
            child: Text(
          L10ns.of(ctx).t8(l10nKey),
          style: Theme.of(context).textTheme.subtitle1,
        )),
        SizedBox(
            width: 160,
            child: TextFormField(
              initialValue: initialValue ?? '',
              autofocus: autofocus ?? false,
              keyboardType:
                  [InputType.INTEGER, InputType.DECIMAL].contains(inputType)
                      ? TextInputType.number
                      : null,
              inputFormatters: inputType == InputType.INTEGER
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : [],
              validator: validator,
              onSaved: onSaved,
            )),
      ],
    );
  }
}
