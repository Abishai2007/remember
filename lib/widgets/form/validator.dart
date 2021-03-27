import 'package:flutter/cupertino.dart';
import 'package:message_core/message_core.dart';

abstract class Validator {
  static final _emailPattern = RegExp(
      r'^(([^<>()\[\]\.,;:\s@\"]+(\.[^<>()\[\]\.,;:\s@\"]+)*)|(\".+\"))@(([^<>()[\]\.,;:\s@\"]+\.)+[^<>()[\]\.,;:\s@\"]{2,})');

  static required(BuildContext ctx) => (val) =>
      val.trim().isEmpty ? L10n.of(ctx).t8('Validator.required') : null;

  static email(BuildContext ctx) => (String val) =>
      _emailPattern.hasMatch(val) ? null : L10n.of(ctx).t8('Validator.email');

  static minLength(BuildContext ctx, int min) => (val) => val.length < min
      ? L10n.of(ctx).t8('Validator.minLength', [min.toString()])
      : null;

  static equal(BuildContext ctx, GlobalKey<FormFieldState> field, l10nKey) =>
      (val) => val != field.currentState.value
          ? L10n.of(ctx).t8('Validator.equal', [L10n.of(ctx).t8(l10nKey)])
          : null;
}
