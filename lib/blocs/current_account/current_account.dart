import 'dart:convert';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/models/collections/collections.dart';
import 'package:remem_me/models/models.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';

import '../../services/book_service.dart';

/// Manages the states and properties of the current account
/// An existing publisher overrules the current account's properties
class CurrentAccount extends Cubit<Account?> {
  Publisher? _publisher;
  Map<String, Book>? _publisherBooks;

  CurrentAccount() : super(null) {
    _loadAccount();
  }

  Stream<Account?> selected() {
    return stream
        .startWith(state)
        .distinct((prev, next) => prev?.id == next?.id)
        .skip(1);
  }

  Future<void> _loadAccount() async {
    final entity = _entityFromSettings();
    if (entity != null) {
      final account = await fromEntity(entity);
      final auth = I<AuthBloc>();
      await auth.stream
          .startWith(auth.state)
          .firstWhere((state) => state is Access);
      debugPrint('Current account loaded from Settings: $account');
      emit(account);
    }
  }

  Future<Account> fromEntity(AccountEntity entity) async {
    final books = await BookService().loadBooks(entity.langRef, entity.canon);
    return Account.fromEntity(entity, books: books);
  }

  /// Sets the current account
  /// needs to be set (and unset) by AccountsBloc
  void setAccount(Account? account) {
    emit(account);
    if (account != null) {
      I<Settings>().put(Settings.CURRENT_ACCOUNT, jsonEncode(account.toJson()));
    } else {
      I<Settings>().delete(Settings.CURRENT_ACCOUNT);
    }
  }

  /// Sets the current account
  /// needs to be set (and unset) by AccountsBloc
  Future<void> setEntity(AccountEntity? entity) async {
    setAccount(entity == null ? null : await fromEntity(entity));
  }

  /// Sets the current publisher
  /// needs to be set (and unset) by CollectionDetailBloc or ShareFlashcardBloc
  Future<void> setPublisher(Publisher? publisher) async {
    _publisher = publisher;
    if (publisher != null) {
      _publisherBooks = await BookService()
          .loadBooks(publisher.langRef, publisher.canon);
    } else {
      _publisherBooks = null;
    }
  }

  /// Works without initialization
  int get id {
    if (state != null) {
      return state!.id;
    } else {
      final entity = _entityFromSettings();
      return entity?.id ?? -1;
    }
  }

  AccountEntity? _entityFromSettings() {
    dynamic result = I<Settings>().get(Settings.CURRENT_ACCOUNT);
    if (result != null) result = jsonDecode(result!);
    return result is Map<String, dynamic>
        ? AccountEntity.fromJson(result)
        : null;
  }

  bool get topicPreferred {
    return _publisher?.topicPreferred ?? state != null && state!.topicPreferred;
  }

  bool get referenceIncluded {
    return _publisher?.referenceIncluded ??
        state != null && state!.referenceIncluded;
  }

  Locale get language {
    return _publisher?.language ?? state?.language ?? const Locale('en');
  }

  Locale get langRef {
    return _publisher?.langRef ?? state?.langRef ?? const Locale('en');
  }

  TextDirection get languageDirection {
    return state?.languageDirection ?? TextDirection.ltr;
  }

  TextDirection get langRefDirection {
    return state?.langRefDirection ?? TextDirection.ltr;
  }

  double get reviewFrequency {
    return state?.reviewFrequency ?? 2.0;
  }

  int get reviewLimit {
    return state?.reviewLimit ?? 128;
  }

  int get dailyGoal {
    return state?.dailyGoal ?? 70;
  }

  int get reviewBatch {
    return state?.reviewBatch ?? 0;
  }

  int get inverseLimit {
    return state?.inverseLimit ?? 7;
  }

  Map<String, Book> get books {
    return _publisherBooks ?? state?.books ?? {};
  }

  String get name {
    return state?.name ?? L10n.current.t8('Account.none');
  }

  String get font {
    var family = _publisher?.fontType.name ??
        state?.fontType.name ??
        FontType.Serif.name;
    if (language.languageCode == 'he' && family == FontType.Serif.name) family += 'Hebrew';
    return family;
  }

  String? get defaultSource {
    return state?.defaultSource;
  }

  VerseOrder get orderNew {
    return state?.orderNew ?? VerseOrder.DATE_DESC;
  }

  VerseOrder get orderDue {
    return state?.orderDue ?? VerseOrder.LEVEL_ASC;
  }

  VerseOrder get orderKnown {
    return state?.orderKnown ?? VerseOrder.CANON_ASC;
  }

  VerseOrder get orderAll {
    return state?.orderAll ?? VerseOrder.CANON_ASC;
  }
}
