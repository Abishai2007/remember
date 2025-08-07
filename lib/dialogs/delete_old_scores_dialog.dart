import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../widgets/widgets.dart';

class DeleteOldScoresDialog extends BaseForm {
  const DeleteOldScoresDialog({super.key});

  @override
  State<StatefulWidget> createState() => _DeleteOldScoresDialogState();
}

class _DeleteOldScoresDialogState extends BaseFormState<DeleteOldScoresDialog> {
  LocalDate? _cutoffDate;

  @override
  Widget build(BuildContext ctx) {
    return AlertDialog(
        content: SizedBox(
            width: double.minPositive,
            child: Stack(children: [
              Form(
                key: formKey,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  ListView(shrinkWrap: true, children: fields(ctx))
                ]),
              ),
              if (isUpdating) const Positioned.fill(child: LoadingIndicator()),
            ])),
        actions: <Widget>[
          TextButton(
              style: TextButton.styleFrom(padding: const EdgeInsets.all(16.0)),
              onPressed: _saveAndPop,
              child:
                  Text(L10n.of(ctx).t8('Scores.deleteOld.action').toUpperCase())),
        ]);
  }

  Future<void> _saveAndPop() async {
    if (formKey.currentState!.validate()) {
      formKey.currentState!.save();
      try {
        setState(() {
          isUpdating = true;
        });
        Navigator.of(context).pop(_cutoffDate);
      } on MessageException catch (e) {
        setState(() {
          errors = e.messages;
        });
      } finally {
        setState(() {
          isUpdating = false;
        });
      }
    }
  }

  @override
  List<Widget> fields(BuildContext ctx) {
    return super.fields(ctx)
      ..addAll([
        DateInput(
          l10nKey: 'Scores.deleteOld.title',
          l10nKeySummary: 'Scores.deleteOld.summary',
          iconData: Icons.delete_sweep_rounded,
          initialValue: LocalDate.today().minusDays(49), // Default to 49 days ago
          onSaved: (value) => _cutoffDate = value,
          onFieldSubmitted: (_) => _saveAndPop(),
          validator: (value) {
            if (value == null) {
              return L10n.of(ctx).t8('General.fieldRequired');
            }
            if (value.compareTo(LocalDate.today()) > 0) {
              return L10n.of(ctx).t8('Scores.deleteOld.futureDate');
            }
            return null;
          },
        ),
      ]);
  }
}